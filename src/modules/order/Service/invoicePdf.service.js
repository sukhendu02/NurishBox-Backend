import { PDFDocument } from 'pdfkit'
import { BadRequestError } from '../../../middleware/ErrorHandler.js'

const LEFT = 42
const RIGHT = 553
const WIDTH = RIGHT - LEFT
const DARK = '#262626'
const MUTED = '#606060'
const LIGHT = '#F0F0F0'

const show = value => value == null || value === '' ? '-' : String(value)
const money = value => {
  const number = Number(value)
  if (!Number.isFinite(number)) throw BadRequestError('Invoice contains an invalid amount')
  return `INR ${number.toFixed(2)}`
}
const write = (doc, value, x, y, width, options = {}) =>
  doc.text(show(value), x, y, { width, ...options })

function formatDate(value) {
  if (!value || Number.isNaN(new Date(value).getTime())) return '-'
  return new Intl.DateTimeFormat('en-IN', {
    timeZone: 'Asia/Kolkata', day: '2-digit', month: 'short', year: 'numeric',
    hour: '2-digit', minute: '2-digit', hour12: true,
  }).format(new Date(value))
}

function drawHeader(doc, invoice, snapshot) {
  doc.rect(LEFT, 45, WIDTH, 4).fill(DARK)
  doc.fillColor(DARK).font('Helvetica-Bold').fontSize(22)
  write(doc, snapshot.issuer.name, LEFT, 65, 320)
  doc.fontSize(18)
  write(doc, 'INVOICE', 375, 68, 178, { align: 'right' })
  doc.fillColor(MUTED).font('Helvetica').fontSize(9)
  write(doc, snapshot.issuer.address, LEFT, 103, WIDTH, { height: 24 })
  write(doc, `Phone: ${show(snapshot.issuer.phone)}`, LEFT, 129, WIDTH)
  write(doc, `FSSAI Lic./Reg. No.: ${show(snapshot.issuer.fssaiNumber)}`, LEFT, 145, WIDTH)

  doc.roundedRect(LEFT, 177, WIDTH, 92, 10).fill(LIGHT)
  const fields = [
    ['Invoice No.', invoice.invoiceNumber, LEFT + 16, 191],
    ['Order No.', snapshot.order?.number, LEFT + 264, 191],
    ['Date and Time', formatDate(invoice.generatedAt || invoice.createdAt), LEFT + 16, 226],
    ['Customer name', snapshot.customer?.name, LEFT + 264, 226],
  ]
  for (const [label, value, x, y] of fields) {
    doc.fillColor(MUTED).font('Helvetica-Bold').fontSize(8)
    write(doc, label, x, y, 230)
    doc.fillColor(DARK).font('Helvetica').fontSize(10)
    write(doc, value, x, y + 12, 230, { height: 20 })
  }
  return 294
}

function drawTableHeader(doc, y) {
  doc.roundedRect(LEFT, y, WIDTH, 28, 5).fill(DARK)
  doc.fillColor('#FFFFFF').font('Helvetica-Bold').fontSize(9)
  write(doc, 'S.No', 51, y + 9, 38)
  write(doc, 'Item description', 96, y + 9, 250)
  write(doc, 'Qty', 352, y + 9, 42, { align: 'right' })
  write(doc, 'Rate (INR)', 404, y + 9, 70, { align: 'right' })
  write(doc, 'Amount (INR)', 479, y + 9, 66, { align: 'right' })
  return y + 28
}

function drawItems(doc, items, startY) {
  let y = drawTableHeader(doc, startY)
  items.forEach((item, index) => {
    doc.font('Helvetica').fontSize(9)
    const rowHeight = Math.max(27, doc.heightOfString(show(item.name), { width: 245 }) + 10)
    if (y + rowHeight > 730) {
      doc.addPage()
      doc.fillColor(DARK).font('Helvetica-Bold').fontSize(11)
      write(doc, 'INVOICE (continued)', LEFT, 42, WIDTH)
      y = drawTableHeader(doc, 70)
    }
    if (index % 2 === 1) doc.rect(LEFT, y, WIDTH, rowHeight).fill(LIGHT)
    doc.fillColor(DARK).font('Helvetica').fontSize(9)
    write(doc, index + 1, 51, y + 8, 38)
    write(doc, item.name, 96, y + 7, 245)
    write(doc, item.quantity, 352, y + 8, 42, { align: 'right' })
    write(doc, money(item.unitPrice), 402, y + 8, 72, { align: 'right' })
    write(doc, money(item.totalPrice), 477, y + 8, 68, { align: 'right' })
    y += rowHeight
  })
  return y
}

function summaryLine(doc, label, value, y) {
  doc.fillColor(MUTED).font('Helvetica').fontSize(9)
  write(doc, label, 347, y, 100)
  doc.fillColor(DARK)
  write(doc, money(value), 450, y, 95, { align: 'right' })
}

function drawFooter(doc, snapshot, startY) {
  if (startY > 500) {
    doc.addPage()
    startY = 65
  }
  const y = startY + 20
  doc.fillColor(DARK).font('Helvetica-Bold').fontSize(10)
  write(doc, 'Payment mode', LEFT, y, 280)
  doc.font('Helvetica').fontSize(9).fillColor(MUTED)
  write(doc, snapshot.payment?.method === 'COD' ? 'Cash on delivery'
    : snapshot.payment?.method === 'RAZORPAY' ? 'Online payment' : 'Not recorded',
  LEFT, y + 17, 280)
  doc.fillColor(DARK).font('Helvetica-Bold').fontSize(10)
  write(doc, 'Recipient and delivery address', LEFT, y + 55, 280)
  doc.fillColor(MUTED).font('Helvetica').fontSize(9)
  write(doc, snapshot.recipient?.name, LEFT, y + 73, 280, { height: 30 })
  write(doc, snapshot.deliveryAddress, LEFT, y + 101, 280, { height: 58 })

  const values = snapshot.amounts
  summaryLine(doc, 'Subtotal', values.subtotal, y)
  summaryLine(doc, 'Delivery fee', values.deliveryFee, y + 21)
  summaryLine(doc, 'Discount', -Number(values.discount), y + 42)
  summaryLine(doc, 'Coupon discount', -Number(values.couponDiscount), y + 63)
  const roundOff = Number(values.total) - Number(values.subtotal)
    - Number(values.deliveryFee) + Number(values.discount) + Number(values.couponDiscount)
  summaryLine(doc, 'Round off', Math.abs(roundOff) < 0.005 ? 0 : roundOff, y + 84)
  doc.roundedRect(335, y + 110, RIGHT - 335, 39, 5).fill(DARK)
  doc.fillColor('#FFFFFF').font('Helvetica-Bold').fontSize(11)
  write(doc, 'GRAND TOTAL', 347, y + 123, 104)
  write(doc, money(values.total), 448, y + 123, 95, { align: 'right' })

  // Leave room for the signature image when one is supplied.
  doc.fillColor(DARK).font('Helvetica-Bold').fontSize(10)
  write(doc, `For ${show(snapshot.issuer.name)}`, 345, 690, 208, { align: 'right' })
  doc.fillColor(MUTED).font('Helvetica').fontSize(9)
  write(doc, 'Authorised Signatory', 345, 754, 208, { align: 'right' })
  doc.fillColor(DARK).font('Helvetica-Bold').fontSize(11)
  write(doc, 'Thank you, visit again!', LEFT, 778, WIDTH, { align: 'center' })
}

// Render the saved snapshot, so changes to an order do not change its invoice values.
export function renderInvoicePdf(invoice) {
  const snapshot = invoice?.snapshot
  if (snapshot?.documentType !== 'INVOICE' || !invoice.invoiceNumber ||
      !Array.isArray(snapshot.items) || snapshot.items.length === 0 ||
      !snapshot.amounts || !snapshot.issuer) {
    throw BadRequestError('A complete invoice is required')
  }
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument({ size: 'A4', margin: LEFT, info: {
      Title: `Invoice ${invoice.invoiceNumber}`, Author: 'Nurishbox',
    } })
    const chunks = []
    doc.on('data', chunk => chunks.push(chunk))
    doc.on('end', () => resolve(Buffer.concat(chunks)))
    doc.on('error', reject)
    try {
      const y = drawHeader(doc, invoice, snapshot)
      drawFooter(doc, snapshot, drawItems(doc, snapshot.items, y))
      doc.end()
    } catch (error) {
      doc.destroy(error)
      reject(error)
    }
  })
}
