const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const dotenv = require('dotenv');
dotenv.config();

const adminRoutes = require('./routes/admin.routes');

const app = express();

app.use(helmet());
app.use(cors());
app.use(morgan('dev'));
app.use(express.json());

app.use('/api/admins', adminRoutes);

app.get('/', (req, res) => {
    res.json({ message: '🚀 ConcourPay API en marche' });
});

module.exports = app;