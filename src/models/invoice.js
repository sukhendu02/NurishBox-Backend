import { DataTypes } from 'sequelize'
import { sequelize } from '../Config/database.js'

// Stores invoice data independently of mutable order data.
const Invoice = sequelize.define('Invoice', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  orderId: {
    type: DataTypes.UUID,
    allowNull: false,
  },
  // Direct owner reference for secure customer invoice lookups.
  userId: {
    type: DataTypes.UUID,
    allowNull: false,
  },
  // Assigned when the invoice snapshot is created.
  invoiceNumber: {
    type: DataTypes.STRING(16),
    allowNull: true,
  },
  status: {
    type: DataTypes.STRING(20),
    allowNull: false,
    defaultValue: 'DRAFT',
  },
  currency: {
    type: DataTypes.STRING(3),
    allowNull: false,
    defaultValue: 'INR',
  },
  totalAmount: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
  },
  // Copy of issuer, customer, items, fees and totals used for the PDF.
  snapshot: {
    type: DataTypes.JSONB,
    allowNull: false,
  },
  // Storage reference is set only after the PDF has been generated.
  pdfStorageKey: {
    type: DataTypes.STRING(500),
    allowNull: true,
  },
  generatedAt: {
    type: DataTypes.DATE,
    allowNull: true,
  },
}, {
  tableName: 'invoices',
  timestamps: true,
  underscored: true,
  indexes: [
    { unique: true, fields: ['order_id'] },
    { unique: true, fields: ['invoice_number'] },
    { fields: ['user_id'] },
  ],
})

Invoice.associate = (models) => {
  Invoice.belongsTo(models.Order, { foreignKey: 'orderId', as: 'order' })
  Invoice.belongsTo(models.User, { foreignKey: 'userId', as: 'user' })
}

export default Invoice
