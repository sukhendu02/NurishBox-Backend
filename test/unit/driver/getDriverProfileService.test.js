import assert from 'node:assert/strict'
import { test } from 'node:test'
import { Op } from 'sequelize'

process.env.DATABASE_URL ||= 'postgres://test:test@localhost:5432/nurishbox_test'

const { default: Driver } = await import('../../../src/models/driver.js')
const { default: DriverDocument } = await import('../../../src/models/driverDocument.js')
const { default: DriverKitchen } = await import('../../../src/models/driverKitchen.js')
const { default: Kitchen } = await import('../../../src/models/kitchen.js')
const { getDriverProfileService } = await import('../../../src/driverModule/auth/service/driverAuth.service.js')

test('returns complete driver profile with documents and active kitchens', async (t) => {
  t.mock.method(Driver, 'findByPk', async (id, options) => {
    assert.equal(id, 'driver-1')
    assert.equal(options.raw, true)
    assert.ok(!options.attributes.includes('fcmToken'))
    assert.ok(!options.attributes.includes('sessionVersion'))
    return {
      id, name: 'Asha', mobile: '9999999999', status: 'ACTIVE', isOnline: true,
      vehicleType: 'Bike', vehicleNumber: 'MP04AB1234', rating_sum: 9,
      rating_count: 2, lastSeenAt: null, verifiedAt: null,
      createdAt: null, updatedAt: null,
    }
  })
  t.mock.method(DriverDocument, 'findAll', async (query) => {
    assert.deepEqual(query.where, { driverId: 'driver-1' })
    return [{ id: 'document-1', docType: 'LICENSE', status: 'VERIFIED' }]
  })
  t.mock.method(DriverKitchen, 'findAll', async (query) => {
    assert.deepEqual(query.where, { driverId: 'driver-1', isActive: true })
    return [{ kitchenId: 'kitchen-1' }]
  })
  t.mock.method(Kitchen, 'findAll', async (query) => {
    assert.deepEqual(query.where.id[Op.in], ['kitchen-1'])
    return [{ id: 'kitchen-1', name: 'Central Kitchen' }]
  })

  const profile = await getDriverProfileService('driver-1')
  assert.equal(profile.name, 'Asha')
  assert.equal(profile.rating, 4.5)
  assert.equal(profile.ratingCount, 2)
  assert.deepEqual(profile.documents, [{ id: 'document-1', docType: 'LICENSE', status: 'VERIFIED' }])
  assert.deepEqual(profile.kitchens, [{ id: 'kitchen-1', name: 'Central Kitchen' }])
  assert.ok(!('fcmToken' in profile))
})

test('returns empty kitchens without querying them when no active mapping exists', async (t) => {
  t.mock.method(Driver, 'findByPk', async () => ({ id: 'driver-1', rating_sum: 0, rating_count: 0 }))
  t.mock.method(DriverDocument, 'findAll', async () => [])
  t.mock.method(DriverKitchen, 'findAll', async () => [])
  t.mock.method(Kitchen, 'findAll', () => assert.fail('kitchens should not be queried'))

  const profile = await getDriverProfileService('driver-1')
  assert.deepEqual(profile.documents, [])
  assert.deepEqual(profile.kitchens, [])
  assert.equal(profile.rating, null)
})
