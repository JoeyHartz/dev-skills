import { findProduct } from './catalog.js';

export function createCart() {
  return { items: [] };
}

export function addItem(cart, productId, quantity) {
  cart.items.push({ productId, quantity });
  return cart;
}

export function calc(cart) {
  return cart.items.reduce((sum, item) => {
    const product = findProduct(item.productId);
    return sum + product.price * item.quantity;
  }, 0);
}
