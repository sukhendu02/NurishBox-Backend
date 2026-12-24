import { Router } from 'express'
import { authenticate } from '../../../middleware/authenticate.js'
import {
  listCustomerNotifications,
  getCustomerUnreadCount,
  markCustomerNotificationRead,
  markAllCustomerNotificationsRead,
} from '../controller/customerNotificationInbox.controller.js'

const router = Router()

router.get('/', authenticate, listCustomerNotifications)
router.get('/unread-count', authenticate, getCustomerUnreadCount)
router.patch('/read-all', authenticate, markAllCustomerNotificationsRead)
router.patch('/:id/read', authenticate, markCustomerNotificationRead)

export default router
