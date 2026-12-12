import fs from 'node:fs';
import path from 'node:path';

const dir = process.argv[2] ?? 'orders';
for (const file of fs.readdirSync(dir)) {
  const order = JSON.parse(fs.readFileSync(path.join(dir, file), 'utf8'));
  fs.appendFileSync('export.csv', `${order.id},${order.total}\n`);
}
