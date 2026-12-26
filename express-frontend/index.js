
const express = require('express');
const axios = require('axios');
const app = express();
const PORT = 3000;
const BACKEND_URL = process.env.BACKEND_URL || 'http://localhost:5000';

app.get('/', async (req, res) => {
  try {
    const response = await axios.get(`${BACKEND_URL}/api`);
    res.send(`<h1>Express Frontend</h1><pre>${JSON.stringify(response.data, null, 2)}</pre>`);
  } catch (err) {
    res.status(500).send(`Error connecting to Flask backend: ${err.message}`);
  }
});

app.listen(PORT, '0.0.0.0', () => console.log(`Express running on port ${PORT}`));
