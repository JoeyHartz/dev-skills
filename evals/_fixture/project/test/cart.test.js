import { test } from 'node:test';
import assert from 'node:assert/strict';
import { createCart, addItem, calc } from '../src/cart.js';

test('totals the cart', () => {
  const cart = addItem(addItem(createCart(), 'p1', 2), 'p3', 1);
  assert.equal(calc(cart), 24);
});
