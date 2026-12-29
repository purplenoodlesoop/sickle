import { xchacha20poly1305 } from "@noble/ciphers/chacha.js";
import { bytesToHex, concatBytes, randomBytes, utf8ToBytes } from "@noble/ciphers/utils.js";
import { hkdf } from "@noble/hashes/hkdf.js";
import { sha256 } from "@noble/hashes/sha2.js";

const derived = (key: Uint8Array, purpose: string): Uint8Array =>
  hkdf(sha256, key, undefined, utf8ToBytes(purpose), 32);

/** A key for this visit, as a group's first device makes it. */
const group = randomBytes(32);
const id = bytesToHex(derived(group, "sickle sync group"));
const key = derived(group, "sickle sync seal");

/** The text as a sealed change: a nonce of its own, the text under the key, and the tag. */
export const seal = (text: string): string => {
  const nonce = randomBytes(24);
  const box = xchacha20poly1305(key, nonce, utf8ToBytes(id)).encrypt(utf8ToBytes(text));
  return bytesToHex(concatBytes(nonce, box));
};
