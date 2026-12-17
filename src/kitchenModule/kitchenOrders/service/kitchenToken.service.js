import Order from '../../../models/order.js'
import OrderItem from '../../../models/orderItem.js'
import { BadRequestError, ConflictError, NotFoundError } from '../../../middleware/ErrorHandler.js'

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i
const PRINTABLE_STATUSES = new Set([
  'PLACED', 'CONFIRMED', 'PREPARING', 'PREPARED', 'OUT_FOR_DELIVERY', 'DELIVERED',
])

// Read only the preparation details for an order owned by this kitchen.
// The order number itself is the token number, so there is no token table.
export async function getKitchenTokenService(kitchenId, orderId) {
  if (typeof orderId !== 'string' || !UUID.test(orderId)) throw BadRequestError('Invalid order ID')
  const order = await Order.findOne({
    where: { id: orderId, kitchenId },
    attributes: ['id', 'orderNumber', 'status', 'placedAt', 'specialInstr'],
    include: [{
      model: OrderItem,
      as: 'items',
      attributes: ['productName', 'quantity'],
    }],
  })
  if (!order) throw NotFoundError('Order')
  if (!PRINTABLE_STATUSES.has(order.status)) {
    throw ConflictError('Kitchen token is unavailable for this order status')
  }
  if (!Array.isArray(order.items) || order.items.length === 0) {
    throw ConflictError('Order has no items to print')
  }
  return {
    orderNumber: order.orderNumber,
    status: order.status,
    placedAt: order.placedAt,
    specialInstructions: order.specialInstr,
    items: order.items.map(item => ({ name: item.productName, quantity: item.quantity })),
  }
}
