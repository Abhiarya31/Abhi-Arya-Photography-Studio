"use strict";

const assert = require("node:assert/strict");
const { once } = require("node:events");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { afterEach, test } = require("node:test");
const { DatabaseSync } = require("node:sqlite");
const { createBookingServer } = require("../server");

const servers = [];

async function startServer() {
  const server = createBookingServer({ databasePath: ":memory:" });
  servers.push(server);
  server.listen(0, "127.0.0.1");
  await once(server, "listening");
  return `http://127.0.0.1:${server.address().port}`;
}

afterEach(async () => {
  await Promise.all(servers.splice(0).map((server) => new Promise((resolve) => {
    server.close(resolve);
  })));
});

function futureDate() {
  const date = new Date();
  date.setUTCDate(date.getUTCDate() + 1);
  return date.toISOString().slice(0, 10);
}

function booking(overrides = {}) {
  return {
    customerName: "  Alex Photographer  ",
    email: "alex@example.com",
    service: "Family Photography",
    appointmentDate: futureDate(),
    appointmentTime: "10:00 AM",
    notes: "Family portraits",
    ...overrides,
  };
}

test("health endpoint reports readiness", async () => {
  const baseUrl = await startServer();
  const response = await fetch(`${baseUrl}/health`);

  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), { status: "ok" });
});

test("valid booking request is accepted as an unconfirmed request", async () => {
  const baseUrl = await startServer();
  const response = await fetch(`${baseUrl}/api/bookings`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(booking()),
  });

  assert.equal(response.status, 201);
  assert.deepEqual(await response.json(), {
    id: 1,
    status: "request",
    message: "Booking request received; the appointment is not confirmed.",
  });
});

test("stores accepted booking requests in SQLite", async () => {
  const directory = fs.mkdtempSync(path.join(os.tmpdir(), "studio-bookings-"));
  const databasePath = path.join(directory, "bookings.sqlite");
  const server = createBookingServer({ databasePath });
  servers.push(server);
  server.listen(0, "127.0.0.1");
  await once(server, "listening");

  try {
    const response = await fetch(`http://127.0.0.1:${server.address().port}/api/bookings`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(booking()),
    });
    assert.equal(response.status, 201);

    await new Promise((resolve) => server.close(resolve));
    servers.splice(servers.indexOf(server), 1);
    const database = new DatabaseSync(databasePath);
    const stored = database.prepare(
      "SELECT customer_name, email, service, status FROM bookings WHERE id = 1",
    ).get();
    database.close();

    assert.deepEqual({ ...stored }, {
      customer_name: "Alex Photographer",
      email: "alex@example.com",
      service: "Family Photography",
      status: "request",
    });
  } finally {
    fs.rmSync(directory, { recursive: true, force: true });
  }
});

test("rejects malformed or incomplete booking data", async () => {
  const baseUrl = await startServer();
  const invalidBookings = [
    ["blank name", { customerName: " \t " }],
    ["malformed email", { email: "not-an-email" }],
    ["unsupported service", { service: "Passport Photos" }],
    ["past date", { appointmentDate: "2000-01-01" }],
    ["unsupported time", { appointmentTime: "08:00 AM" }],
  ];

  for (const [label, overrides] of invalidBookings) {
    const response = await fetch(`${baseUrl}/api/bookings`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(booking(overrides)),
    });

    assert.equal(response.status, 400, label);
    assert.ok((await response.json()).error, label);
  }
});

test("rejects non-JSON and unknown requests", async () => {
  const baseUrl = await startServer();
  const contentTypeResponse = await fetch(`${baseUrl}/api/bookings`, {
    method: "POST",
    headers: { "Content-Type": "text/plain" },
    body: "{}",
  });
  const routeResponse = await fetch(`${baseUrl}/api/missing`);

  assert.equal(contentTypeResponse.status, 415);
  assert.equal(routeResponse.status, 404);
});
