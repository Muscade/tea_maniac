import Anthropic from '@anthropic-ai/sdk';
import {onCall, HttpsError} from 'firebase-functions/v2/https';
import {requireAdmin} from '../utils/auth_helpers';
import {AutoFillRequest, AutoFillResponse} from '../types';

export const llmAutoFill = onCall(
  {secrets: ['ANTHROPIC_API_KEY']},
  async (request) => {
    await requireAdmin(request.auth?.uid);

    const {photoBase64, locale} = request.data as AutoFillRequest;
    if (!photoBase64) {
      throw new HttpsError('invalid-argument', 'photoBase64 is required');
    }

    const client = new Anthropic({apiKey: process.env.ANTHROPIC_API_KEY});
    const ac = new AbortController();
    const timer = setTimeout(() => ac.abort(), 25000);

    try {
      const msg = await client.messages.create(
        {
          model: 'claude-haiku-4-5-20251001',
          max_tokens: 512,
          messages: [
            {
              role: 'user',
              content: [
                {
                  type: 'image',
                  source: {
                    type: 'base64',
                    media_type: 'image/jpeg',
                    data: photoBase64,
                  },
                },
                {
                  type: 'text',
                  text:
                    'Analyse this tea bag packaging. Reply ONLY with valid JSON (no markdown): ' +
                    '{"name": string|null, "brand": string|null, ' +
                    '"teaType": "black"|"green"|"white"|"oolong"|"pu_erh"|"herbal"|"fruit"|"rooibos"|"other"|null, ' +
                    '"country": string|null, "tags": string[], "notes": string|null, ' +
                    '"confidence": "high"|"medium"|"low"}. ' +
                    `Language for text values: ${locale}`,
                },
              ],
            },
          ],
        },
        {signal: ac.signal}
      );
      clearTimeout(timer);

      const rawText =
        msg.content[0].type === 'text' ? msg.content[0].text : '{}';
      // Strip markdown code fences if model wraps response
      const text = rawText
        .replace(/^```(?:json)?\s*/i, '')
        .replace(/\s*```\s*$/i, '')
        .trim();
      const json = JSON.parse(text) as AutoFillResponse;
      return json;
    } catch (e: unknown) {
      clearTimeout(timer);
      console.error('[llmAutoFill] error:', e);
      if (e instanceof Error && e.name === 'AbortError') {
        throw new HttpsError('deadline-exceeded', 'Analysis timed out');
      }
      throw new HttpsError('internal', String(e));
    }
  }
);
