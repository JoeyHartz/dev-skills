const products = [
  { id: 'p1', name: 'Mug', price: 12 },
  { id: 'p2', name: 'Tote bag', price: 18 },
];

export function findProduct(id) {
  return products.find((product) => product.id === id);
}
