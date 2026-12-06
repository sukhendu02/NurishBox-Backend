import { Router } from "express";
const router = Router();

import { authenticate } from "../../../middleware/authenticate.js";
import { placeOrder, getOrderDetails, trackOrder, cancelOrder } from "../Controller/orderController.js";

// PLACE ORDER
router.post("/place-order", authenticate, placeOrder)

router.get("/:orderId", authenticate, getOrderDetails)

router.get("/track/:orderId", authenticate, trackOrder)

router.post("/my/:orderId/cancel", authenticate, cancelOrder)

export default router;
