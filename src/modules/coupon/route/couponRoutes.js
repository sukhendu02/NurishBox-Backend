import { Router } from "express";
import { authenticate } from "../../../middleware/authenticate.js";
const router = Router();
import { applyCoupon,removeCoupon,getAvailableCoupons } from "../controller/couponController.js";
// PLACE ORDER

router.post('/',authenticate,applyCoupon);
router.post('/remove',authenticate,removeCoupon);

// Verify a supplied token so signed-in customers receive personal offers.
router.get('/available', (req, res, next) => {
    if (req.headers.authorization) return authenticate(req, res, next);
    next();
}, getAvailableCoupons);
export default router;
