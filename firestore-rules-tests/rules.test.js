'use strict';

const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');
const { readFileSync } = require('fs');
const { resolve } = require('path');

const PROJECT_ID = 'tea-maniac-test';
const RULES_PATH = resolve(__dirname, '..', 'firestore.rules');

let testEnv;

// UIDs used in tests
const ADMIN_UID = 'admin-user-001';
const VIEWER_UID = 'viewer-user-001';
const OTHER_UID = 'other-user-001';

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: PROJECT_ID,
    firestore: {
      rules: readFileSync(RULES_PATH, 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });

  // Seed: mark ADMIN_UID as admin
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await db.doc(`admins/${ADMIN_UID}`).set({ grantedAt: new Date() });
    await db.doc('settings/global').set({ publicCatalogueEnabled: false });
    await db.doc('tea_bags/tea001').set({
      name: 'Darjeeling',
      brand: 'Dilmah',
      teaType: 'black',
      country: 'India',
      imageUrl: 'https://example.com/img.jpg',
      tags: ['floral'],
      ratings: { taste: 5 },
      notes: 'Very good',
      acquisition: { source: 'gift' },
      createdBy: ADMIN_UID,
      searchTokens: [],
    });
    await db.doc(`trade_proposals/prop001`).set({
      fromUserId: VIEWER_UID,
      fromUserName: 'Viewer',
      targetTeaBagId: 'tea001',
      message: 'Would like to trade',
      status: 'pending',
      createdAt: new Date(),
    });
    await db.doc(`users/${VIEWER_UID}`).set({ role: 'viewer', displayName: 'Viewer' });
  });
});

afterAll(async () => {
  await testEnv.cleanup();
});

afterEach(async () => {
  // Do not clear data between tests — seed is set once
});

// ---------------------------------------------------------------------------
// /tea_bags
// ---------------------------------------------------------------------------
describe('/tea_bags', () => {
  it('Admin reads any tea bag — ALLOW', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    await assertSucceeds(db.doc('tea_bags/tea001').get());
  });

  it('Admin creates tea bag — ALLOW', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    await assertSucceeds(
      db.doc('tea_bags/tea-new').set({ name: 'New Tea', brand: 'Brand', teaType: 'green' }),
    );
  });

  it('Admin updates tea bag — ALLOW', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    await assertSucceeds(db.doc('tea_bags/tea001').update({ notes: 'Updated' }));
  });

  it('Admin deletes tea bag — ALLOW', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    // Create a throwaway doc to delete
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().doc('tea_bags/to-delete').set({ name: 'Temp' });
    });
    await assertSucceeds(db.doc('tea_bags/to-delete').delete());
  });

  it('Viewer reads tea bag — ALLOW', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertSucceeds(db.doc('tea_bags/tea001').get());
  });

  it('Viewer creates tea bag — DENY', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertFails(
      db.doc('tea_bags/viewer-tea').set({ name: 'Forbidden', brand: 'X', teaType: 'green' }),
    );
  });

  it('Viewer updates tea bag — DENY', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertFails(db.doc('tea_bags/tea001').update({ notes: 'Hacked' }));
  });

  it('Anonymous reads tea bag when public catalogue OFF — DENY', async () => {
    const db = testEnv.unauthenticatedContext().firestore();
    await assertFails(db.doc('tea_bags/tea001').get());
  });

  it('Anonymous reads tea bag when public catalogue ON — ALLOW', async () => {
    // Enable public catalogue
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().doc('settings/global').set({ publicCatalogueEnabled: true });
    });

    const db = testEnv.unauthenticatedContext().firestore();
    await assertSucceeds(db.doc('tea_bags/tea001').get());

    // Disable again
    await testEnv.withSecurityRulesDisabled(async (ctx) => {
      await ctx.firestore().doc('settings/global').set({ publicCatalogueEnabled: false });
    });
  });
});

// ---------------------------------------------------------------------------
// /admins
// ---------------------------------------------------------------------------
describe('/admins', () => {
  it('Admin reads /admins document — ALLOW', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    await assertSucceeds(db.doc(`admins/${ADMIN_UID}`).get());
  });

  it('Viewer reads /admins document — DENY', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertFails(db.doc(`admins/${ADMIN_UID}`).get());
  });

  it('Client writes /admins document — DENY', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    await assertFails(db.doc('admins/anyone').set({ grantedAt: new Date() }));
  });
});

// ---------------------------------------------------------------------------
// /users
// ---------------------------------------------------------------------------
describe('/users', () => {
  it('User updates own role field — DENY', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertFails(db.doc(`users/${VIEWER_UID}`).update({ role: 'admin' }));
  });

  it('Admin updates role field in any /users doc — ALLOW', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    await assertSucceeds(db.doc(`users/${VIEWER_UID}`).update({ role: 'viewer' }));
  });
});

// ---------------------------------------------------------------------------
// /trade_proposals
// ---------------------------------------------------------------------------
describe('/trade_proposals', () => {
  it('Viewer creates trade proposal — ALLOW', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertSucceeds(
      db.collection('trade_proposals').add({
        fromUserId: VIEWER_UID,
        fromUserName: 'Viewer',
        targetTeaBagId: 'tea001',
        message: 'Trade?',
        status: 'pending',
        createdAt: new Date(),
      }),
    );
  });

  it('Viewer updates trade proposal status — DENY', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertFails(db.doc('trade_proposals/prop001').update({ status: 'accepted' }));
  });
});

// ---------------------------------------------------------------------------
// /settings
// ---------------------------------------------------------------------------
describe('/settings', () => {
  it('Unauthenticated reads /settings/global — ALLOW', async () => {
    const db = testEnv.unauthenticatedContext().firestore();
    await assertSucceeds(db.doc('settings/global').get());
  });
});

// ---------------------------------------------------------------------------
// /brands
// ---------------------------------------------------------------------------
describe('/brands', () => {
  it('Admin reads /brands — ALLOW', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    await assertSucceeds(db.collection('brands').get());
  });

  it('Admin writes /brands — ALLOW', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    await assertSucceeds(db.collection('brands').add({ name: 'Twinings' }));
  });

  it('Viewer reads /brands — ALLOW', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertSucceeds(db.collection('brands').get());
  });

  it('Viewer writes /brands — DENY', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertFails(db.collection('brands').add({ name: 'Sneaky' }));
  });

  it('Anonymous reads /brands — DENY', async () => {
    const db = testEnv.unauthenticatedContext().firestore();
    await assertFails(db.collection('brands').get());
  });
});

// ---------------------------------------------------------------------------
// /tags
// ---------------------------------------------------------------------------
describe('/tags', () => {
  it('Admin reads /tags — ALLOW', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    await assertSucceeds(db.collection('tags').get());
  });

  it('Admin writes /tags — ALLOW', async () => {
    const db = testEnv.authenticatedContext(ADMIN_UID).firestore();
    await assertSucceeds(db.collection('tags').add({ name: 'organic' }));
  });

  it('Viewer reads /tags — ALLOW', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertSucceeds(db.collection('tags').get());
  });

  it('Viewer writes /tags — DENY', async () => {
    const db = testEnv.authenticatedContext(VIEWER_UID).firestore();
    await assertFails(db.collection('tags').add({ name: 'sneaky' }));
  });

  it('Anonymous reads /tags — DENY', async () => {
    const db = testEnv.unauthenticatedContext().firestore();
    await assertFails(db.collection('tags').get());
  });
});
