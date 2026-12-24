import { writeFile } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'
import { renderInvoicePdf } from '../src/modules/order/Service/invoicePdf.service.js'

// Fictional order data previews the layout without exposing a customer record.
const invoice = {
  invoiceNumber: 'NB123456789ABCDE',
  generatedAt: new Date('2026-12-15T12:00:00+05:30'),
  snapshot: {
    documentType: 'INVOICE',
    issuer: {
      name: 'Nurishbox',
      address: '1, Shanti Niketan A-sector, Govindpura, Bhopal 462023',
      phone: '9999999999 (TEST)',
      fssaiNumber: '123456789 (TEST)',
    },
    customer: { name: 'Test Customer' },
    order: { number: 'NB-20261215-0001' },
    payment: { method: 'COD' },
    recipient: { name: 'Test Recipient' },
    deliveryAddress: '10 Test Road, Bhopal, Madhya Pradesh 462023',
    items: [
      { name: 'Vegetable Meal Bowl', quantity: 2, unitPrice: '150.00', totalPrice: '300.00' },
      { name: 'Fresh Fruit Cup', quantity: 1, unitPrice: '80.00', totalPrice: '80.00' },
      { name: 'Lemon Drink', quantity: 1, unitPrice: '40.00', totalPrice: '40.00' },
    ],
    amounts: {
      subtotal: '420.00', deliveryFee: '30.00', discount: '20.00',
      couponDiscount: '0.00', total: '430.00',
    },
  },
}

const output = fileURLToPath(new URL('../docs/invoice-preview.pdf', import.meta.url))
await writeFile(output, await renderInvoicePdf(invoice))
console.log(`Invoice preview written to ${output}`)
