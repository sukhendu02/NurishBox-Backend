import { Router } from "express";
const router = Router();

import { authenticate } from "../../../middleware/authenticate.js";
import { placeOrder, getOrderDetails, trackOrder, cancelOrder, downloadInvoice } from "../Controller/orderController.js";
import { createRateLimitMiddleware } from '../../../middleware/rate-limit.middleware.js'
import { invoiceDownloadPolicy } from '../../../insfrastrucure/rate-limit/rate-limit.policies.js'

const invoiceDownloadRateLimit = createRateLimitMiddleware(undefined, undefined, () => [invoiceDownloadPolicy])

// PLACE ORDER
router.post("/place-order", authenticate, placeOrder)

// The user policy runs after authenticate; the shared global IP policy runs first.
router.get('/:orderId/invoice', authenticate, invoiceDownloadRateLimit, downloadInvoice)

router.get("/:orderId", authenticate, getOrderDetails)

router.get("/track/:orderId", authenticate, trackOrder)

router.post("/my/:orderId/cancel", authenticate, cancelOrder)

export default router;
