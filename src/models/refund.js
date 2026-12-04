import { DataTypes } from 'sequelize'
import { sequelize } from '../Config/database.js'

const Refund = sequelize.define(
  'Refund',
  {
    id: {
      type: DataTypes.UUID,
      defaultValue: DataTypes.UUIDV4,
      primaryKey: true,
    },
    paymentId: {
      type: DataTypes.UUID,
      allowNull: false,
      references: { model: 'payments', key: 'id' },
    },
    amount: {
      type: DataTypes.DECIMAL(10, 2),
      allowNull: false,
      validate: { min: 0.01 },
    },
    status: {
      type: DataTypes.ENUM('PENDING', 'PROCESSING', 'PROCESSED', 'FAILED'),
      allowNull: false,
      defaultValue: 'PENDING',
    },
    reason: {
      type: DataTypes.ENUM(
        'PAYMENT_EXPIRED',
        'ORDER_CANCELLED',
        'DUPLICATE_PAYMENT',
        'CUSTOMER_COMPLAINT',
        'OTHER',
      ),
      allowNull: false,
    },
    remarks: {
      type: DataTypes.TEXT,
      allowNull: true,
    },
    operationKey: {
      type: DataTypes.STRING,
      allowNull: false,
      unique: true,
    },
    razorpayRefundId: {
      type: DataTypes.STRING,
      allowNull: true,
      unique: true,
    },
    processedAt: {
      type: DataTypes.DATE,
      allowNull: true,
    },
    failedAt: {
      type: DataTypes.DATE,
      allowNull: true,
    },
    failureMessage: {
      type: DataTypes.STRING,
      allowNull: true,
    },
  },
  {
    tableName: 'refunds',
    timestamps: true,
    underscored: true,
    indexes: [
      { fields: ['payment_id'] },
      { fields: ['status'] },
    ],
  },
)

Refund.associate = (models) => {
  Refund.belongsTo(models.Payment, { foreignKey: 'paymentId', as: 'payment' })
}

export default Refund
