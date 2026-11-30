/*
 * Filename: /server/db.js
 *
 * This file configures the MySQL connection pool used by RoadReady.
 *
 * Responsibilities:
 * - Load database configuration from environment variables.
 * - Create the MySQL connection pool.
 * - Configure connection pooling and connection limits.
 * - Export the database pool for use by server routes.
 *
 * This file does NOT:
 * - Define API routes.
 * - Handle user authentication.
 * - Render pages.
 * - Contain frontend JavaScript.
 *
 * Database queries are performed by the appropriate server route files.
 */

const mysql = require("mysql2/promise");
const path = require('path');
require('dotenv').config({ 
  path: path.resolve(__dirname, '../.env') 
});

const isSocket = process.env.DB_HOST && process.env.DB_HOST.startsWith('/cloudsql/');

const pool = mysql.createPool({
    ...(isSocket
        ? { socketPath: process.env.DB_HOST }
        : { host: process.env.DB_HOST, port: Number(process.env.DB_PORT) || 3306 }),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,

    // Return DATE columns as plain "YYYY-MM-DD" strings (no timezone shifting)
    dateStrings: ["DATE"],

    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});

module.exports = pool;
