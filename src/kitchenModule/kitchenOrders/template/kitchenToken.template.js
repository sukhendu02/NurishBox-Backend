// 80 mm receipt layout. PDFKit uses points; 80 mm is about 227 points.
export const TOKEN_WIDTH = 227
const LEFT = 14
const CONTENT_WIDTH = TOKEN_WIDTH - LEFT * 2
const ITEM_WIDTH = CONTENT_WIDTH - 37
const DARK = '#172033'
const MUTED = '#596274'

function placedTime(value) {
  if (!value) return 'Time unavailable'
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return 'Time unavailable'
  return new Intl.DateTimeFormat('en-IN', {
    timeZone: 'Asia/Kolkata', day: '2-digit', month: 'short', year: 'numeric',
    hour: '2-digit', minute: '2-digit', hour12: true,
  }).format(date)
}

function textHeight(doc, value, width, font = 'Helvetica', size = 9) {
  doc.font(font).fontSize(size)
  return doc.heightOfString(String(value), { width })
}

// Measure content before adding the page so long item names and notes fit.
export function measureKitchenToken(doc, token) {
  let y = 75
  y += textHeight(doc, `Order: ${token.orderNumber}`, CONTENT_WIDTH, 'Helvetica-Bold', 10) + 5
  y += textHeight(doc, `Placed: ${placedTime(token.placedAt)}`, CONTENT_WIDTH) + 4
  y += textHeight(doc, `Status: ${token.status}`, CONTENT_WIDTH) + 13
  y += 23
  const rows = token.items.map(item => {
    const height = Math.max(25, textHeight(doc, item.name, ITEM_WIDTH, 'Helvetica', 10) + 10)
    y += height
    return height
  })
  y += 13
  const instructions = token.specialInstructions?.trim() || 'None'
  y += 17 + textHeight(doc, instructions, CONTENT_WIDTH, 'Helvetica', 9) + 32
  return { height: Math.max(280, Math.ceil(y)), rows, instructions }
}

export function drawKitchenToken(doc, token, layout) {
  doc.fillColor(DARK).font('Helvetica-Bold').fontSize(17)
    .text('NURISHBOX', LEFT, 17, { width: CONTENT_WIDTH, align: 'center' })
  doc.fontSize(10).text('KITCHEN ORDER TOKEN', LEFT, 42, {
    width: CONTENT_WIDTH, align: 'center',
  })
  doc.moveTo(LEFT, 63).lineTo(TOKEN_WIDTH - LEFT, 63).lineWidth(0.7).strokeColor(MUTED).stroke()

  let y = 75
  doc.fillColor(DARK).font('Helvetica-Bold').fontSize(10)
  doc.text(`Order: ${token.orderNumber}`, LEFT, y, { width: CONTENT_WIDTH })
  y += textHeight(doc, `Order: ${token.orderNumber}`, CONTENT_WIDTH, 'Helvetica-Bold', 10) + 5
  doc.fillColor(MUTED).font('Helvetica').fontSize(9)
  doc.text(`Placed: ${placedTime(token.placedAt)}`, LEFT, y, { width: CONTENT_WIDTH })
  y += textHeight(doc, `Placed: ${placedTime(token.placedAt)}`, CONTENT_WIDTH) + 4
  doc.text(`Status: ${token.status}`, LEFT, y, { width: CONTENT_WIDTH })
  y += textHeight(doc, `Status: ${token.status}`, CONTENT_WIDTH) + 13

  doc.moveTo(LEFT, y).lineTo(TOKEN_WIDTH - LEFT, y).lineWidth(0.7).strokeColor(DARK).stroke()
  y += 8
  doc.fillColor(DARK).font('Helvetica-Bold').fontSize(9)
  doc.text('ITEM', LEFT, y, { width: ITEM_WIDTH })
  doc.text('QTY', LEFT + ITEM_WIDTH, y, { width: 37, align: 'right' })
  y += 15
  for (const [index, item] of token.items.entries()) {
    doc.font('Helvetica').fontSize(10).fillColor(DARK)
    doc.text(item.name, LEFT, y + 4, { width: ITEM_WIDTH })
    doc.font('Helvetica-Bold').text(String(item.quantity), LEFT + ITEM_WIDTH, y + 4, {
      width: 37, align: 'right',
    })
    y += layout.rows[index]
  }
  doc.moveTo(LEFT, y).lineTo(TOKEN_WIDTH - LEFT, y).lineWidth(0.7).strokeColor(MUTED).stroke()
  y += 13
  doc.fillColor(DARK).font('Helvetica-Bold').fontSize(9)
    .text('SPECIAL INSTRUCTIONS', LEFT, y, { width: CONTENT_WIDTH })
  y += 17
  doc.font('Helvetica').fontSize(9).text(layout.instructions, LEFT, y, { width: CONTENT_WIDTH })
  doc.fillColor(MUTED).font('Helvetica').fontSize(8)
    .text('For kitchen use', LEFT, layout.height - 24, { width: CONTENT_WIDTH, align: 'center' })
}
