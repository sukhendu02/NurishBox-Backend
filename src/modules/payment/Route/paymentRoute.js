
import { Router } from "express";
import { authenticate } from "../../../middleware/authenticate.js";
const router = Router();
import { releaseRetryPaymentController, retryPaymentController, verifyPayment } from "../Controller/paymentController.js";

router.post('/:orderId/retry', authenticate, retryPaymentController)
router.post('/:orderId/retry/release', authenticate, releaseRetryPaymentController)
router.post("/verify",authenticate,verifyPayment)

export default router;
