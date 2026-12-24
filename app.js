import express, { Router } from "express";
import cors from "cors";

import swaggerUi from "swagger-ui-express";
import swaggerSpec from "./src/Config/swagger.js";


// import authRoute from "./src/modules/auth/Route/authRoute"
import authRoute from "./src/modules/auth/Route/authRoute.js";
import cartRoute from "./src/modules/cart/route/cartRoute.js"
import productRoute from "./src/modules/products/route/productRoute.js"
import userRoute from "./src/modules/user/route/userRoute.js"
import orderRoute from "./src/modules/order/Routes/orderRoute.js"
import paymentRoute from "./src/modules/payment/Route/paymentRoute.js"
import couponRoute from "./src/modules/coupon/route/couponRoutes.js"
import customerNotifications from './src/modules/notifications/routes/customerNotificationInbox.routes.js'
import { errorHandler, notFoundHandler } from "./src/middleware/ErrorHandler.js";
import { sessionMiddleware } from "./src/middleware/sessionMiddleware.js";
import cookieParser from "cookie-parser";
import webhookRoute from "./src/modules/payment/Route/webhookRoute.js"
import { rateLimitMiddleware } from "./src/insfrastrucure/rate-limit/index.js"
import { BULL_BOARD_PATH, localOnly, bullBoardMiddleware } from './src/insfrastrucure/bullmq/bull-board.js'


// KITCHEN IMPORTS 
import kitchenAuth from "./src/kitchenModule/kitchenAuth/routes/auth.route.js"
import kitchenCatalog from "./src/kitchenModule/kitchenCatalog/route/catalog.route.js"
import kitchenOrder from "./src/kitchenModule/kitchenOrders/route/order.route.js"
import kitchenSettings from "./src/kitchenModule/kitchenSettings/route/setting.route.js"
import kitchenReports from "./src/kitchenModule/kitchenReport/route/report.route.js"
import kitchenNotifications from './src/modules/notifications/routes/notificationInbox.routes.js'


// DRIVER IMPORTS
import driverAuth from "./src/driverModule/auth/route/driverauth.route.js"
import driverOrder from './src/driverModule/order/route/driverOrder.route.js'
import driverNotifications from './src/driverModule/notification/route/driverNotification.route.js'


const app = express();


app.set("trust proxy", 1);

// Enable CORS
const localExpoOrigin = /^http:\/\/(?:10(?:\.\d{1,3}){3}|172\.(?:1[6-9]|2\d|3[01])(?:\.\d{1,3}){2}|192\.168(?:\.\d{1,3}){2}):8081$/;
const allowedOrigins = [
  "http://localhost:5173",
  "http://localhost:5174",
  "http://localhost:8081",
  process.env.FRONTEND_URL,
  process.env.KITCHEN_FRONTEND_URL,
].filter(Boolean);

app.use(cors({
  origin: process.env.NODE_ENV === "production" ? allowedOrigins : [...allowedOrigins, localExpoOrigin],
  credentials: true,
  methods: ["GET", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"],
  allowedHeaders: ["Content-Type", "Authorization", "x-idempotency-key", "x-address-id"],
}));

// OTP phone policies need the JSON body before the shared limiter runs.
app.use([
  '/api/v1/auth/send-otp',
  '/api/v1/auth/verify-otp',
  '/api/v1/driver/auth/send-otp',
  '/api/v1/driver/auth/verify-otp',
], express.json());

// One middleware applies the central policies; webhook and SSE exceptions
// are defined in rate-limit.policies.js.
app.use('/api/v1', rateLimitMiddleware);

app.use("/api/v1/webhook", webhookRoute)



// API docs (skip in production if the API is private)
if (process.env.NODE_ENV !== "production") {
  app.use("/api-docs", swaggerUi.serve, swaggerUi.setup(swaggerSpec));
  app.get("/api-docs.json", (req, res) => res.json(swaggerSpec));
}

// Development queue monitor; the gate applies to its HTML, assets, and API.
if (process.env.NODE_ENV === 'development') {
  app.use(BULL_BOARD_PATH, localOnly, bullBoardMiddleware)
}

// Body parser
app.use(express.json());

app.use(cookieParser());         // must be before sessionMiddleware
app.use(sessionMiddleware);




// USER ROUTES
app.use("/api/v1/auth", authRoute);
app.use("/api/v1/cart", cartRoute);
app.use("/api/v1/menu", productRoute)
app.use("/api/v1/user", userRoute)
app.use("/api/v1/order", orderRoute)
app.use("/api/v1/payment", paymentRoute)
app.use("/api/v1/coupon", couponRoute)
app.use('/api/v1/notifications', customerNotifications)



// KITCHEN ROUTES

app.use("/api/v1/kitchen/auth", kitchenAuth);

app.use("/api/v1/kitchen/product", kitchenCatalog);

app.use("/api/v1/kitchen/orders", kitchenOrder);

app.use("/api/v1/kitchen/settings", kitchenSettings);

app.use("/api/v1/kitchen/reports", kitchenReports);
app.use('/api/v1/kitchen/notifications', kitchenNotifications);



// DRIVER ROUTES
app.use("/api/v1/driver/auth", driverAuth);

app.use("/api/v1/driver/order", driverOrder);
app.use("/api/v1/driver/notifications", driverNotifications);






// Health check
app.get("/health", (req, res) => {
  res.status(200).json({ status: "OK" });
});
// // API VERSIONING
// app.use("/api/v1", (req, res) => {
//   res.status(200).json({ message: "Welcome to the API version 1" });

// });

// ── 404 — must be AFTER all routes ───────────────────────────────
app.use(notFoundHandler);

// ── Global error handler — must be LAST ──────────────────────────
app.use(errorHandler);

export default app;
