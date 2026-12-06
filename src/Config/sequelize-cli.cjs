require('dotenv').config()

const base = { url: process.env.DATABASE_URL, dialect: 'postgres' }
module.exports = {
  development: base,
  test: base,
  production: {
    ...base,
    dialectOptions: { ssl: { require: true, rejectUnauthorized: false } },
  },
}
