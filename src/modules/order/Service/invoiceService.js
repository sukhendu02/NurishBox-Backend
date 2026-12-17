import { randomBytes } from 'node:crypto'
import { UniqueConstraintError } from 'sequelize'
import { sequelize } from '../../../Config/database.js'
import { BadRequestError, NotFoundError } from '../../../middleware/ErrorHandler.js'
import Invoice from '../../../models/invoice.js'
import Order from '../../../models/order.js'
import OrderItem from '../../../models/orderItem.js'
import Address from '../../../models/address.js'
import Delivery from '../../../models/delivery.js'
import Payment from '../../../models/payment.js'
import { User } from '../../auth/Models/user.js'

// The database unique index guards rare number collisions across API instances.
const makeInvoiceNumber = () => `NB${randomBytes(7).toString('hex').toUpperCase()}`

const money = value => {
    const amount = Number(value ?? 0)
    if (!Number.isFinite(amount)) throw BadRequestError('Invoice amount is invalid')
    return amount.toFixed(2)
}

// Create one immutable invoice snapshot per delivered order.
export async function createInvoiceService(orderId) {
    if (!orderId) throw BadRequestError('Order ID is required')

    // A number collision is extremely unlikely, but a new transaction can safely retry it.
    for (let attempt = 0; attempt < 3; attempt += 1) {
        try {
            return await sequelize.transaction(async transaction => {
                // Locking the order serializes two requests for the same invoice.
                const order = await Order.findByPk(orderId, {
                    transaction,
                    lock: transaction.LOCK.UPDATE,
                })
                if (!order) throw NotFoundError('Order')
                if (order.status !== 'DELIVERED') throw BadRequestError('Invoice is available after delivery')

                const existing = await Invoice.findOne({ where: { orderId }, transaction })
                if (existing) return existing

                const items = await OrderItem.findAll({
                    where: { orderId },
                    order: [['createdAt', 'ASC'], ['id', 'ASC']],
                    transaction,
                })
                if (items.length === 0) throw BadRequestError('Order has no items')
                if (Number(order.taxAmt) !== 0) {
                    throw BadRequestError('A non-GST invoice cannot include a tax amount')
                }
                if (!Number.isFinite(Number(order.totalAmt)) || Number(order.totalAmt) < 0) {
                    throw BadRequestError('Order total is invalid')
                }

                // All reads share one PostgreSQL transaction connection.
                const user = await User.findByPk(order.userId, { transaction })
                const address = await Address.findByPk(order.addressId, { transaction })
                const delivery = await Delivery.findOne({ where: { orderId }, transaction })
                const payment = await Payment.findOne({
                    where: { orderId }, order: [['createdAt', 'DESC']], transaction,
                })
                if (!user) throw NotFoundError('Customer')
                if (!address && !delivery?.dropAddress) throw NotFoundError('Delivery address')

                // Delivery keeps the drop address captured at assignment; use the saved address
                // record for orders that have not reached a driver yet.
                const deliveryAddress = delivery?.dropAddress || [
                    address.line1, address.line2, address.landmark,
                    address.city, address.state, address.pincode, address.country,
                ].filter(Boolean).join(', ')

                // Copy values now so later order or catalog changes cannot alter the invoice.
                const snapshot = {
                    documentType: 'INVOICE',
                    issuer: {
                        name: process.env.INVOICE_ISSUER_NAME || 'Nurishbox',
                        address: process.env.INVOICE_ISSUER_ADDRESS || '1, Shanti Niketan A-sector, Govindpura, Bhopal 462023',
                        phone: process.env.INVOICE_ISSUER_PHONE || '9999999999 (TEST)',
                        fssaiNumber: process.env.INVOICE_FSSAI_NUMBER || '123456789 (TEST)',
                    },
                    customer: { id: user.id, name: user.name || address?.receiversName || null, phone: user.phone || null },
                    recipient: {
                        name: delivery?.customerName || address?.receiversName || user.name || null,
                    },
                    deliveryAddress,
                    payment: { method: payment?.method || null },
                    order: {
                        id: order.id,
                        number: order.orderNumber,
                        status: order.status,
                        placedAt: order.placedAt?.toISOString() || null,
                        kitchenId: order.kitchenId,
                    },
                    items: items.map(item => ({
                        name: item.productName,
                        quantity: item.quantity,
                        unitPrice: money(item.unitPrice),
                        totalPrice: money(item.totalPrice),
                    })),
                    amounts: {
                        subtotal: money(order.subtotal),
                        deliveryFee: money(order.deliveryFee),
                        discount: money(order.discountAmt),
                        couponDiscount: money(order.couponDiscountAmount),
                        total: money(order.totalAmt),
                    },
                    currency: 'INR',
                }

                return Invoice.create({
                    orderId,
                    userId: order.userId,
                    invoiceNumber: makeInvoiceNumber(),
                    status: 'GENERATED',
                    generatedAt: new Date(),
                    currency: 'INR',
                    totalAmount: order.totalAmt,
                    snapshot,
                }, { transaction })
            })
        } catch (error) {
            if (!(error instanceof UniqueConstraintError)) throw error
            // Another request may have won the order's unique index; return its record.
            const existing = await Invoice.findOne({ where: { orderId } })
            if (existing) return existing
            if (attempt === 2) throw error
        }
    }
}

// Customer-facing reads must match both the invoice ID and its owner.
export async function getInvoiceForUserService(userId, invoiceId) {
    if (!userId || !invoiceId) throw BadRequestError('User ID and invoice ID are required')

    const invoice = await Invoice.findOne({
        where: { id: invoiceId, userId },
    })
    if (!invoice) throw NotFoundError('Invoice')
    return invoice
}
