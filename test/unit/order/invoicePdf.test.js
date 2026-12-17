import test from 'node:test'
import assert from 'node:assert/strict'
import { renderInvoicePdf } from '../../../src/modules/order/Service/invoicePdf.service.js'

const invoice = itemCount => ({
  invoiceNumber: 'NB123456789ABCDE',
  snapshot: {
    documentType: 'INVOICE',
    issuer: { name: 'NurishBox (TEST DETAILS)', address: 'TEST ADDRESS, INDIA', fssaiNumber: 'TEST-ONLY' },
    customer: { name: 'Test Customer', phone: '0000000000' },
    recipient: { name: 'Test Recipient' },
    deliveryAddress: 'Sample delivery address, India',
    order: { number: 'TEST-ORDER-1', status: 'DELIVERED' },
    items: Array.from({ length: itemCount }, (_, index) => ({
      name: `Test food item ${index + 1}`,
      quantity: 1,
      unitPrice: '100.00',
      totalPrice: '100.00',
    })),
    amounts: {
      subtotal: '100.00', deliveryFee: '0.00', discount: '0.00',
      couponDiscount: '0.00', total: '100.00',
    },
  },
})

test('renders an invoice as a PDF buffer', async () => {
  const pdf = await renderInvoicePdf(invoice(2))
  assert.equal(pdf.subarray(0, 5).toString(), '%PDF-')
  assert.ok(pdf.length > 1000)
  const pages = pdf.toString('latin1').match(/\/Type \/Page\b/g) || []
  assert.equal(pages.length, 1)
})

test('long item lists continue on another page', async () => {
  const pdf = await renderInvoicePdf(invoice(90))
  const pages = pdf.toString('latin1').match(/\/Type \/Page\b/g) || []
  assert.ok(pages.length > 1)
})

test('refuses a document without an invoice snapshot', () => {
  assert.throws(() => renderInvoicePdf({ ...invoice(1), snapshot: null }))
})
