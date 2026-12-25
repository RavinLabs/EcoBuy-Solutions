import { randomUUID } from "node:crypto";
import { DynamoDBClient } from "@aws-sdk/client-dynamodb";
import {
  DynamoDBDocumentClient,
  GetCommand,
  PutCommand,
  QueryCommand
} from "@aws-sdk/lib-dynamodb";

const tableName = process.env.TABLE_NAME;
const documentClient = DynamoDBDocumentClient.from(new DynamoDBClient({}));
const maxBodyBytes = 8192;
const maxDistinctItems = 10;
const maxQuantityPerProduct = 5;

function response(statusCode, body) {
  return {
    statusCode,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": "no-store"
    },
    body: JSON.stringify(body)
  };
}

function routeFor(event) {
  if (typeof event.routeKey === "string") {
    return event.routeKey;
  }
  const method = event.requestContext?.http?.method || "";
  const path = event.rawPath || "";
  return method + " " + path;
}

function readJsonBody(event) {
  const bodyText = event.isBase64Encoded
    ? Buffer.from(event.body || "", "base64").toString("utf8")
    : event.body || "";
  if (Buffer.byteLength(bodyText, "utf8") > maxBodyBytes) {
    throw new Error("BODY_TOO_LARGE");
  }
  try {
    return JSON.parse(bodyText);
  } catch {
    throw new Error("INVALID_JSON");
  }
}

function validObjectWithKeys(value, expectedKeys) {
  if (value === null || typeof value !== "object" || Array.isArray(value)) {
    return false;
  }
  const actual = Object.keys(value).sort();
  const expected = expectedKeys.slice().sort();
  return actual.length === expected.length && actual.every((key, index) => key === expected[index]);
}

function productIdFromRecord(record) {
  if (typeof record.productId === "string") {
    return record.productId;
  }
  return typeof record.SK === "string" ? record.SK.replace(/^PRODUCT#/, "") : "";
}

async function listProducts() {
  const result = await documentClient.send(new QueryCommand({
    TableName: tableName,
    KeyConditionExpression: "PK = :catalog",
    ExpressionAttributeValues: { ":catalog": "CATALOG" },
    ScanIndexForward: true
  }));
  const products = (result.Items || [])
    .filter((record) => typeof record.SK === "string" && record.SK.startsWith("PRODUCT#"))
    .map((record) => ({
      productId: productIdFromRecord(record),
      name: record.name,
      category: record.category,
      description: record.description,
      priceCents: record.priceCents
    }))
    .filter((product) =>
      product.productId &&
      typeof product.name === "string" &&
      typeof product.category === "string" &&
      typeof product.description === "string" &&
      Number.isSafeInteger(product.priceCents) &&
      product.priceCents >= 0
    );
  return response(200, { products });
}

async function readOrderItems(body) {
  if (!validObjectWithKeys(body, ["items"]) || !Array.isArray(body.items)) {
    return { error: "Request must contain only an items array." };
  }
  if (body.items.length < 1 || body.items.length > maxDistinctItems) {
    return { error: "Select between 1 and 10 distinct products." };
  }

  const seen = new Set();
  const requested = [];
  for (const item of body.items) {
    if (!validObjectWithKeys(item, ["productId", "quantity"])) {
      return { error: "Each item must contain only productId and quantity." };
    }
    if (
      typeof item.productId !== "string" ||
      !/^[a-z0-9-]{1,48}$/.test(item.productId) ||
      !Number.isInteger(item.quantity) ||
      item.quantity < 1 ||
      item.quantity > maxQuantityPerProduct
    ) {
      return { error: "Product ID or quantity is outside the demo limits." };
    }
    if (seen.has(item.productId)) {
      return { error: "Duplicate product IDs are not accepted; update the quantity instead." };
    }
    seen.add(item.productId);
    requested.push(item);
  }

  const records = await Promise.all(requested.map((item) =>
    documentClient.send(new GetCommand({
      TableName: tableName,
      Key: { PK: "CATALOG", SK: "PRODUCT#" + item.productId },
      ProjectionExpression: "productId, #name, priceCents",
      ExpressionAttributeNames: { "#name": "name" }
    }))
  ));

  const orderItems = [];
  for (let index = 0; index < records.length; index += 1) {
    const product = records[index].Item;
    const requestedItem = requested[index];
    if (
      !product ||
      !Number.isSafeInteger(product.priceCents) ||
      product.priceCents < 0
    ) {
      return { error: "One or more selected products are unavailable." };
    }
    orderItems.push({
      productId: requestedItem.productId,
      productName: product.name,
      quantity: requestedItem.quantity,
      unitPriceCents: product.priceCents
    });
  }
  return { orderItems };
}

async function createMockOrder(event) {
  let body;
  try {
    body = readJsonBody(event);
  } catch (error) {
    return response(400, {
      message: error.message === "BODY_TOO_LARGE" ? "Request is too large." : "Request body must be valid JSON."
    });
  }

  const result = await readOrderItems(body);
  if (result.error) {
    return response(400, { message: result.error });
  }

  const totalCents = result.orderItems.reduce(
    (total, item) => total + item.quantity * item.unitPriceCents,
    0
  );
  if (!Number.isSafeInteger(totalCents)) {
    return response(400, { message: "Order total is outside the demo limits." });
  }

  const orderId = randomUUID();
  const createdAt = new Date().toISOString();
  await documentClient.send(new PutCommand({
    TableName: tableName,
    Item: {
      PK: "ORDER#" + orderId,
      SK: "META",
      createdAt,
      items: result.orderItems,
      totalCents,
      status: "DEMO"
    },
    ConditionExpression: "attribute_not_exists(PK) AND attribute_not_exists(SK)"
  }));

  return response(201, {
    orderId,
    status: "DEMO",
    totalCents,
    message: "Mock order recorded. No payment was taken."
  });
}

export async function handler(event, context) {
  const route = routeFor(event);
  if (!tableName) {
    console.error(JSON.stringify({
      event: "configuration_error",
      requestId: context?.awsRequestId,
      route,
      missing: "TABLE_NAME"
    }));
    return response(500, { message: "Demo service configuration is incomplete." });
  }

  try {
    if (route === "GET /products") {
      return await listProducts();
    }
    if (route === "POST /demo-orders") {
      return await createMockOrder(event);
    }
    return response(404, { message: "Route not found." });
  } catch (error) {
    console.error(JSON.stringify({
      event: "request_failed",
      requestId: context?.awsRequestId,
      route,
      errorName: error?.name || "Error"
    }));
    return response(500, { message: "The demo request could not be completed." });
  }
}
