import { Router } from 'express'
import { kitchenAuth } from '../../../middleware/kitchenAuth.js'
import {
  getKitchenUnreadCount,
  listKitchenNotifications,
  markKitchenNotificationRead,
} from '../controller/notificationInbox.controller.js'

const router = Router()

router.get('/', kitchenAuth, listKitchenNotifications)
router.get('/unread-count', kitchenAuth, getKitchenUnreadCount)
router.patch('/:id/read', kitchenAuth, markKitchenNotificationRead)

export default router
