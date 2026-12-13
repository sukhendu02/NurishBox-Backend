import { Router } from 'express'
import { driverAuth } from '../../../middleware/driverAuth.js'
import { clearNotifications, listNotifications, markRead, unreadCount } from '../controller/driverNotification.controller.js'

const router = Router()

router.get('/', driverAuth, listNotifications)
router.get('/unread-count', driverAuth, unreadCount)
router.post('/read', driverAuth, markRead)
router.delete('/', driverAuth, clearNotifications)

export default router
