const express = require('express');
const app = express();

app.get('/', (req, res) => {
  res.json({
    application: 'CYB6102 Lab 4',
    status: 'Running',
    security: 'Secure DevOps Pipeline'
  });
});

app.listen(3000, '0.0.0.0');
