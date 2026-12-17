import { PDFDocument } from 'pdfkit'
import { BadRequestError } from '../../../middleware/ErrorHandler.js'
import { drawKitchenToken, measureKitchenToken, TOKEN_WIDTH } from '../template/kitchenToken.template.js'

// Generate on demand from the order item snapshot; nothing is saved to disk.
export function renderKitchenTokenPdf(token) {
  if (!token?.orderNumber || !Array.isArray(token.items) || token.items.length === 0 ||
      token.items.some(item => !item?.name || !Number.isInteger(item.quantity) || item.quantity < 1)) {
    throw BadRequestError('A complete kitchen token is required')
  }
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument({ autoFirstPage: false, margin: 0, info: {
      Title: `Kitchen token ${token.orderNumber}`, Author: 'Nurishbox',
    } })
    const chunks = []
    doc.on('data', chunk => chunks.push(chunk))
    doc.on('end', () => resolve(Buffer.concat(chunks)))
    doc.on('error', reject)
    try {
      const layout = measureKitchenToken(doc, token)
      doc.addPage({ size: [TOKEN_WIDTH, layout.height], margin: 0 })
      drawKitchenToken(doc, token, layout)
      doc.end()
    } catch (error) {
      doc.destroy(error)
      reject(error)
    }
  })
}
