import test from 'node:test'
import assert from 'node:assert/strict'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'
process.env.NODE_ENV = 'test'

const { sequelize } = await import('../../../src/Config/database.js')
const { default: Invoice } = await import('../../../src/models/invoice.js')
const { default: Order } = await import('../../../src/models/order.js')
const { default: OrderItem } = await import('../../../src/models/orderItem.js')
const { default: Address } = await import('../../../src/models/address.js')
const { default: Delivery } = await import('../../../src/models/delivery.js')
const { default: Payment } = await import('../../../src/models/payment.js')
const { User } = await import('../../../src/modules/auth/Models/user.js')
const { createInvoiceService, getInvoiceForUserService } =
  await import('../../../src/modules/order/Service/invoiceService.js')

test('invoice creation saves the owner and a generated number', async t => {
  const transaction = { LOCK: { UPDATE: 'UPDATE' } }
  t.mock.method(sequelize, 'transaction', callback => callback(transaction))
  t.mock.method(Order, 'findByPk', async () => ({
    id: 'order-1', userId: 'user-1', addressId: 'address-1', orderNumber: 'TEST-1',
    status: 'DELIVERED', placedAt: new Date('2026-12-14T00:00:00Z'),
    kitchenId: 'kitchen-1', taxAmt: '0.00', subtotal: '100.00',
    deliveryFee: '0.00', discountAmt: '0.00', couponDiscountAmount: '0.00', totalAmt: '100.00',
  }))
  t.mock.method(Invoice, 'findOne', async () => null)
  t.mock.method(OrderItem, 'findAll', async () => [{
    productName: 'Test Bowl', quantity: 1, unitPrice: '100.00', totalPrice: '100.00',
  }])
  t.mock.method(User, 'findByPk', async () => ({ id: 'user-1', name: 'Test User', phone: '0000000000' }))
  t.mock.method(Address, 'findByPk', async () => ({
    receiversName: 'Test User', line1: 'Test Street', city: 'Test City', state: 'Test State',
    pincode: '000000', country: 'India',
  }))
  t.mock.method(Delivery, 'findOne', async () => null)
  t.mock.method(Payment, 'findOne', async () => ({ method: 'COD' }))
  t.mock.method(Invoice, 'create', async (values, options) => {
    assert.equal(options.transaction, transaction)
    assert.equal(values.orderId, 'order-1')
    assert.equal(values.userId, 'user-1')
    assert.match(values.invoiceNumber, /^NB[0-9A-F]{14}$/)
    assert.equal(values.snapshot.documentType, 'INVOICE')
    assert.equal(values.status, 'GENERATED')
    assert.equal(values.snapshot.customer.name, 'Test User')
    assert.equal(values.snapshot.recipient.name, 'Test User')
    assert.equal(values.snapshot.deliveryPerson, undefined)
    assert.equal(values.snapshot.payment.method, 'COD')
    return values
  })

  await createInvoiceService('order-1')
})

test('owner lookup scopes the invoice query by user ID', async t => {
  const expected = { id: 'invoice-1', userId: 'user-1' }
  t.mock.method(Invoice, 'findOne', async query => {
    assert.deepEqual(query.where, { id: 'invoice-1', userId: 'user-1' })
    return expected
  })
  assert.equal(await getInvoiceForUserService('user-1', 'invoice-1'), expected)
})
