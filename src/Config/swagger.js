import swaggerJsdoc from "swagger-jsdoc";
import path from "path";
import { fileURLToPath } from "url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const options = {
    definition: {
        openapi: "3.0.3",
        info: {
            title: "Food Ordering API",
            version: "1.0.0",
            description: "APIs for the customer app, kitchen panel, and driver app",
        },
        servers: [
            { url: "http://localhost:3000", description: "Local" }, // use your real port
        ],
        tags: [
            { name: "Auth", description: "Customer authentication" },
            { name: "Cart" },
            { name: "Menu" },
            { name: "User" },
            { name: "Order" },
            { name: "Payment" },
            { name: "Coupon" },
            { name: "Kitchen - Auth" },
            { name: "Kitchen - Product" },
            { name: "Kitchen - Orders" },
            { name: "Kitchen - Settings" },
            { name: "Kitchen - Reports" },
            { name: "Driver - Auth" },
            { name: "Driver - Order" },
        ],
        components: {
            securitySchemes: {
                bearerAuth: { type: "http", scheme: "bearer", bearerFormat: "JWT" },
                // Rename "token" to your actual cookie name
                cookieAuth: { type: "apiKey", in: "cookie", name: "token" },
            },
            parameters: {
                IdempotencyKey: {
                    in: "header",
                    name: "x-idempotency-key",
                    schema: { type: "string" },
                    description: "Unique key to prevent duplicate requests",
                },
                AddressId: {
                    in: "header",
                    name: "x-address-id",
                    schema: { type: "string" },
                    description: "Selected delivery address ID",
                },
            },
            schemas: {
                Error: {
                    type: "object",
                    properties: {
                        success: { type: "boolean", example: false },
                        message: { type: "string", example: "Something went wrong" },
                    },
                },
            },
        },
    },
    // Absolute path so it works no matter where you start the server from
    apis: [path.join(__dirname, "../**/*.js")],
};

export default swaggerJsdoc(options);