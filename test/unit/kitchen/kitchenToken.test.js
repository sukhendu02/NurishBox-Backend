import assert from 'node:assert/strict'
import { test } from 'node:test'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Order } = await import('../../../src/models/order.js')
const { getKitchenTokenService } = await import('../../../src/kitchenModule/kitchenOrders/service/kitchenToken.service.js')
const { renderKitchenTokenPdf } = await import('../../../src/kitchenModule/kitchenOrders/service/kitchenTokenPdf.service.js')
const { downloadKitchenToken } = await import('../../../src/kitchenModule/kitchenOrders/controller/order.controller.js')
const { default: router } = await import('../../../src/kitchenModule/kitchenOrders/route/order.route.js')

const kitchenId = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa'
const orderId = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'
const order = {
  orderNumber: 'ODHOLHUO92329', status: 'PLACED',
  placedAt: new Date('2026-12-17T05:00:00.000Z'), specialInstr: 'Less spice',
  items: [{ productName: 'Paneer Bowl', quantity: 2 }, { productName: 'Sweet Lassi', quantity: 1 }],
}

test('kitchen token route requires kitchen authentication', () => {
  const route = router.stack.find(layer => layer.route?.path === '/:id/token')?.route
  assert.ok(route?.methods.get)
  assert.equal(route.stack[0].handle.name, 'kitchenAuth')
})

test('token fetch uses kitchen ownership and only preparation fields', async t => {
  t.mock.method(Order, 'findOne', async query => {
    assert.deepEqual(query.where, { id: orderId, kitchenId })
    assert.deepEqual(query.include[0].attributes, ['productName', 'quantity'])
    return order
  })
  assert.deepEqual(await getKitchenTokenService(kitchenId, orderId), {
    orderNumber: order.orderNumber, status: order.status,
    placedAt: order.placedAt, specialInstructions: 'Less spice',
    items: [{ name: 'Paneer Bowl', quantity: 2 }, { name: 'Sweet Lassi', quantity: 1 }],
  })
})

test('token fetch hides foreign orders and rejects orders awaiting payment or cancelled', async t => {
  const find = t.mock.method(Order, 'findOne', async () => null)
  await assert.rejects(getKitchenTokenService(kitchenId, orderId), { statusCode: 404 })
  find.mock.mockImplementation(async () => ({ ...order, status: 'PENDING' }))
  await assert.rejects(getKitchenTokenService(kitchenId, orderId), { statusCode: 409 })
  find.mock.mockImplementation(async () => ({ ...order, status: 'CANCELLED' }))
  await assert.rejects(getKitchenTokenService(kitchenId, orderId), { statusCode: 409 })
  await assert.rejects(getKitchenTokenService(kitchenId, 'invalid'), { statusCode: 400 })
  assert.equal(find.mock.callCount(), 3)
})

test('PDF renders an 80 mm token and controller returns it for the authenticated kitchen', async t => {
  t.mock.method(Order, 'findOne', async query => {
    assert.equal(query.where.kitchenId, kitchenId)
    return order
  })
  const headers = {}
  const res = {
    statusCode: 200,
    setHeader(name, value) { headers[name] = value },
    status(code) { this.statusCode = code; return this },
    send(body) { this.body = body; return this },
  }
  await downloadKitchenToken({ kitchenAuth: { kitchenId }, params: { id: orderId } }, res)
  assert.equal(res.statusCode, 200)
  assert.equal(headers['Content-Type'], 'application/pdf')
  assert.match(headers['Content-Disposition'], /nurishbox-kitchen-token-ODHOLHUO92329\.pdf/)
  assert.equal(headers['Content-Length'], String(res.body.length))
  assert.equal(res.body.subarray(0, 4).toString(), '%PDF')
  assert.ok(res.body.length > 1000)

  assert.throws(() => renderKitchenTokenPdf({ ...order, items: [] }), { statusCode: 400 })
})
