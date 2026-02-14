const PROFANITY = [
  'fuck',
  'shit',
  'bitch',
  'asshole',
  'cunt',
  'nigger',
  'faggot',
];

// Keep this list small + explicit for MVP; expand with your policy.
const TABOO = [
  'self harm',
  'suicide',
  'kill myself',
  'child porn',
];

function normalize(s: string): string {
  return s.toLowerCase().replace(/\s+/g, ' ').trim();
}

export function moderateOrThrow(text: string): string {
  const trimmed = text.trim();
  if (!trimmed) throw new Error('empty');
  if (trimmed.length > 500) throw new Error('too_long');

  const n = normalize(trimmed);

  for (const w of PROFANITY) {
    const re = new RegExp(`\\b${escapeRegExp(w)}\\b`, 'i');
    if (re.test(n)) throw new Error('profanity');
  }
  for (const p of TABOO) {
    if (n.includes(p)) throw new Error('taboo');
  }

  return trimmed;
}

function escapeRegExp(s: string): string {
  return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

