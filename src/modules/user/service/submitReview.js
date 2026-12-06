import { BadRequestError, ForbiddenError } from '../../../middleware/ErrorHandler.js'
import { sequelize } from '../../../Config/database.js'
import Delivery from '../../../models/delivery.js'
import Driver from '../../../models/driver.js'
import DriverReview from '../../../models/driverReview.js'
import Order from '../../../models/order.js'
import OrderItem from '../../../models/orderItem.js'
import Product from '../../../models/product.js'
import ProductReview from '../../../models/productReview.js'
import { UniqueConstraintError } from 'sequelize'

export const submitReviewService = async (orderId, userId, items = [], driver = null) => {
  if (!Array.isArray(items) || items.some(item => !Number.isInteger(item.rating) || item.rating < 1 || item.rating > 5) ||
      (driver && (!Number.isInteger(driver.rating) || driver.rating < 1 || driver.rating > 5))) {
    throw BadRequestError('Ratings must be whole numbers from 1 to 5')
  }

  await sequelize.transaction(async transaction => {
    const order = await Order.findOne({
      where: { id: orderId, userId, status: ['DELIVERED', 'REFUNDED'] },
      transaction,
    })
    if (!order) throw ForbiddenError('Order not found or not eligible for review')

    for (const item of items) {
      const orderItem = await OrderItem.findOne({
        where: { id: item.orderItemId, orderId },
        transaction,
      })
      if (!orderItem) throw BadRequestError('Invalid order item')

      try {
        await ProductReview.create({
          order_item_id: orderItem.id,
          product_id: orderItem.productId,
          user_id: userId,
          rating: item.rating,
          review: item.review?.trim() || null,
        }, { transaction })
      } catch (error) {
        if (error instanceof UniqueConstraintError) throw BadRequestError('This order has already been reviewed')
        throw error
      }
      await Product.increment(
        { rating_sum: item.rating, rating_count: 1 },
        { where: { id: orderItem.productId }, transaction },
      )
    }

    if (driver) {
      const delivery = await Delivery.findOne({ where: { orderId }, transaction })
      if (!delivery || !delivery.driverId) throw BadRequestError('Delivery not found')
      await DriverReview.create({
        delivery_id: delivery.id,
        driver_id: delivery.driverId,
        user_id: userId,
        rating: driver.rating,
        review: driver.review?.trim() || null,
      }, { transaction })
      await Driver.increment(
        { rating_sum: driver.rating, rating_count: 1 },
        { where: { id: delivery.driverId }, transaction },
      )
    }
  })

  return { message: 'Thanks for your feedback' }
}
