// Mock firebase-functions/v2/https before any imports.
jest.mock('firebase-functions/v2/https', () => ({
  onCall: (_opts: unknown, handler: Function) => handler,
  HttpsError: class HttpsError extends Error {
    code: string;
    constructor(code: string, message: string) {
      super(message);
      this.code = code;
      this.name = 'HttpsError';
    }
  },
}));

// Mock auth helper.
const mockRequireAdmin = jest.fn();
jest.mock('../utils/auth_helpers', () => ({
  requireAdmin: (...args: unknown[]) => mockRequireAdmin(...args),
}));

// Mock Firebase Admin to avoid initialisation.
jest.mock('../utils/firebase_admin', () => ({db: {}, auth: {}}));

// Mock Anthropic SDK — define mockCreate inside the factory to avoid hoisting issues.
jest.mock('@anthropic-ai/sdk', () => {
  const mockCreate = jest.fn();
  function MockAnthropic(this: unknown) {
    return {messages: {create: mockCreate}};
  }
  (MockAnthropic as unknown as {__mockCreate: jest.Mock}).__mockCreate = mockCreate;
  return {__esModule: true, default: MockAnthropic};
});

// Load handler AFTER all mocks are registered.
// eslint-disable-next-line @typescript-eslint/no-require-imports
const {llmAutoFill} = require('./autofill') as {
  llmAutoFill: (req: {auth?: {uid: string}; data: unknown}) => Promise<unknown>;
};

// Retrieve the inner mockCreate from the factory.
// eslint-disable-next-line @typescript-eslint/no-require-imports
const mockCreate = (jest.requireMock('@anthropic-ai/sdk').default as {__mockCreate: jest.Mock}).__mockCreate;

describe('llmAutoFill', () => {
  beforeEach(() => jest.clearAllMocks());

  it('throws unauthenticated when uid is undefined', async () => {
    mockRequireAdmin.mockRejectedValue(
      Object.assign(new Error('Authentication required'), {code: 'unauthenticated'})
    );
    await expect(
      llmAutoFill({auth: undefined, data: {photoBase64: 'abc', locale: 'en'}})
    ).rejects.toMatchObject({code: 'unauthenticated'});
  });

  it('throws permission-denied for non-admin uid', async () => {
    mockRequireAdmin.mockRejectedValue(
      Object.assign(new Error('Admin access required'), {code: 'permission-denied'})
    );
    await expect(
      llmAutoFill({auth: {uid: 'viewer'}, data: {photoBase64: 'abc', locale: 'en'}})
    ).rejects.toMatchObject({code: 'permission-denied'});
  });

  it('throws invalid-argument when photoBase64 is empty', async () => {
    mockRequireAdmin.mockResolvedValue(undefined);
    await expect(
      llmAutoFill({auth: {uid: 'admin'}, data: {photoBase64: '', locale: 'en'}})
    ).rejects.toMatchObject({code: 'invalid-argument'});
  });

  it('returns parsed AutoFillResponse for valid admin + photo', async () => {
    mockRequireAdmin.mockResolvedValue(undefined);
    const fakeResponse = {
      name: 'Natural Rooibos',
      brand: 'Dilmah',
      teaType: 'rooibos',
      country: 'Sri Lanka',
      tags: ['rooibos', 'caffeine-free'],
      notes: null,
      confidence: 'high',
    };
    mockCreate.mockResolvedValue({
      content: [{type: 'text', text: JSON.stringify(fakeResponse)}],
    });
    const result = await llmAutoFill({
      auth: {uid: 'admin'},
      data: {photoBase64: 'base64data', locale: 'en'},
    });
    expect(result).toEqual(fakeResponse);
  });

  it('throws deadline-exceeded on AbortError', async () => {
    mockRequireAdmin.mockResolvedValue(undefined);
    const abortErr = new Error('aborted');
    abortErr.name = 'AbortError';
    mockCreate.mockRejectedValue(abortErr);
    await expect(
      llmAutoFill({auth: {uid: 'admin'}, data: {photoBase64: 'base64data', locale: 'en'}})
    ).rejects.toMatchObject({code: 'deadline-exceeded'});
  });
});
