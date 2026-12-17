import { writeFile } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'
import { renderKitchenTokenPdf } from '../src/kitchenModule/kitchenOrders/service/kitchenTokenPdf.service.js'

// Synthetic preview for checking the receipt layout without customer data.
const token = {
  orderNumber: 'OD-SAMPLE-001',
  status: 'PLACED',
  placedAt: new Date('2026-12-17T05:00:00.000Z'),
  specialInstructions: 'Less spice. Pack the drink separately.',
  items: [
    { name: 'Paneer Bowl', quantity: 2 },
    { name: 'Sweet Lassi', quantity: 1 },
    { name: 'Whole Wheat Wrap with Extra Vegetables', quantity: 3 },
  ],
}

const output = fileURLToPath(new URL('../docs/kitchen-token-preview.pdf', import.meta.url))
await writeFile(output, await renderKitchenTokenPdf(token))
console.log(`Wrote ${output}`)
