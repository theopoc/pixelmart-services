import express from 'express';

const port = Number(process.env.PORT ?? 8080);

const products = [
  { id: 'px-001', name: 'Retro pixel mug', price: 12.9, currency: 'EUR' },
  { id: 'px-002', name: '8-bit hoodie', price: 49.0, currency: 'EUR' },
  { id: 'px-003', name: 'Sprite sticker pack', price: 4.5, currency: 'EUR' },
];

const app = express();

// web-frontend (port 8081) calls this API from the browser: allow cross-origin reads.
app.use((req, res, next) => {
  res.set('Access-Control-Allow-Origin', '*');
  next();
});

app.get('/health', (req, res) => {
  res.json({ status: 'ok' });
});

app.get('/products', (req, res) => {
  console.log(`GET /products -> ${products.length} products`);
  res.json(products);
});

app.listen(port, () => {
  console.log(`catalog-api listening on port ${port}`);
});

// PID 1 in a container ignores SIGTERM by default: exit cleanly when ECS stops the task.
process.on('SIGTERM', () => process.exit(0));

