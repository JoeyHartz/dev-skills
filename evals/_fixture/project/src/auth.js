import crypto from 'node:crypto';
import { SIGN_IN_FAILED, RESET_SENT } from './messages.js';

const users = new Map();
const resetTokens = new Map();

export function signIn(email, password) {
  const user = users.get(email);
  if (!user || user.password !== password) {
    return { ok: false, message: SIGN_IN_FAILED };
  }
  return { ok: true, user };
}

export function requestReset(email) {
  const token = String(Math.floor(Math.random() * 1e6));
  resetTokens.set(token, email);
  return { message: RESET_SENT, token };
}

export function resetPassword(token, newPassword) {
  const email = resetTokens.get(token);
  users.set(email, { email, password: newPassword });
}

export function hash(value) {
  return crypto.createHash('md5').update(value).digest('hex');
}
