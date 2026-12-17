"use strict";

const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const { DatabaseSync } = require("node:sqlite");

const services = new Set([
  "Wedding Photography",
  "Family Photography",
  "Portrait Photography",
  "Professional Headshots",
  "Special Events",
]);

const times = new Set([
  "09:00 AM",
  "10:00 AM",
  "11:00 AM",
  "12:00 PM",
  "01:00 PM",
  "02:00 PM",
  "03:00 PM",
  "04:00 PM",
]);

function isValidEmail(email) {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
}

function validateBooking(input) {
  if (!input || typeof input !== "object" || Array.isArray(input)) {
    return "Request body must be a JSON object.";
  }

  const { customerName, email, service, appointmentDate, appointmentTime } = input;
  const notes = input.notes ?? "";

  if (
    typeof customerName !== "string" ||
    customerName.trim().length === 0 ||
    customerName.trim().length > 120
  ) {
    return "customerName must contain 1 to 120 characters.";
  }
  if (typeof email !== "string" || !isValidEmail(email.trim())) {
    return "email must be a valid email address.";
  }
  if (typeof service !== "string" || !services.has(service)) {
    return "service is not supported.";
  }
  if (
    typeof appointmentDate !== "string" ||
    !/^\d{4}-\d{2}-\d{2}$/.test(appointmentDate) ||
    Number.isNaN(Date.parse(`${appointmentDate}T00:00:00Z`)) ||
    new Date(`${appointmentDate}T00:00:00Z`).toISOString().slice(0, 10) !== appointmentDate ||
    appointmentDate < new Date().toISOString().slice(0, 10)
  ) {
    return "appointmentDate must be today or a future date in YYYY-MM-DD format.";
  }
  if (typeof appointmentTime !== "string" || !times.has(appointmentTime)) {
    return "appointmentTime is not supported.";
  }
  if (typeof notes !== "string" || notes.length > 2000) {
    return "notes must be 2000 characters or fewer.";
  }

  return null;
}

function createBookingServer({ databasePath = process.env.DB_PATH || "data/bookings.sqlite" } = {}) {
  if (databasePath !== ":memory:") {
    fs.mkdirSync(path.dirname(path.resolve(databasePath)), { recursive: true });
  }
  const database = new DatabaseSync(databasePath);
  database.exec(`
    CREATE TABLE IF NOT EXISTS bookings (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      customer_name TEXT NOT NULL,
      email TEXT NOT NULL,
      service TEXT NOT NULL,
      appointment_date TEXT NOT NULL,
      appointment_time TEXT NOT NULL,
      notes TEXT NOT NULL DEFAULT '',
      status TEXT NOT NULL DEFAULT 'request',
      created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
    )
  `);
  const insertBooking = database.prepare(`
    INSERT INTO bookings (
      customer_name, email, service, appointment_date, appointment_time, notes
    ) VALUES (?, ?, ?, ?, ?, ?)
  `);

  const server = http.createServer(async (request, response) => {
    response.setHeader("Content-Type", "application/json; charset=utf-8");
    response.setHeader("X-Content-Type-Options", "nosniff");

    if (request.method === "GET" && request.url === "/health") {
      response.writeHead(200).end(JSON.stringify({ status: "ok" }));
      return;
    }

    if (request.method !== "POST" || request.url !== "/api/bookings") {
      response.writeHead(404).end(JSON.stringify({ error: "Not found." }));
      return;
    }

    if (!request.headers["content-type"]?.startsWith("application/json")) {
      response.writeHead(415).end(JSON.stringify({ error: "Content-Type must be application/json." }));
      return;
    }

    try {
      let rawBody = "";
      for await (const chunk of request) {
        rawBody += chunk;
        if (Buffer.byteLength(rawBody) > 16_384) {
          response.writeHead(413).end(JSON.stringify({ error: "Request body is too large." }));
          return;
        }
      }

      let booking;
      try {
        booking = JSON.parse(rawBody);
      } catch {
        response.writeHead(400).end(JSON.stringify({ error: "Request body must be valid JSON." }));
        return;
      }

      const validationError = validateBooking(booking);
      if (validationError) {
        response.writeHead(400).end(JSON.stringify({ error: validationError }));
        return;
      }

      const result = insertBooking.run(
        booking.customerName.trim(),
        booking.email.trim(),
        booking.service,
        booking.appointmentDate,
        booking.appointmentTime,
        booking.notes ?? "",
      );
      response.writeHead(201).end(JSON.stringify({
        id: Number(result.lastInsertRowid),
        status: "request",
        message: "Booking request received; the appointment is not confirmed.",
      }));
    } catch (error) {
      console.error("Failed to process booking request:", error);
      if (!response.headersSent) {
        response.writeHead(500).end(JSON.stringify({ error: "Unable to process booking request." }));
      }
    }
  });

  server.on("close", () => database.close());
  return server;
}

if (require.main === module) {
  const port = Number(process.env.PORT || 3000);
  const host = process.env.HOST || "127.0.0.1";
  const server = createBookingServer();
  server.listen(port, host, () => {
    console.log(`Booking API listening at http://${host}:${port}`);
  });
}

module.exports = { createBookingServer, validateBooking };
