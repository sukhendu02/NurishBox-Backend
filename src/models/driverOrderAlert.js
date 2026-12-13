import { DataTypes } from 'sequelize'
import { sequelize } from '../Config/database.js'

// One transient NEW_ORDER alert attempt per order and eligible driver.
const DriverOrderAlert = sequelize.define('DriverOrderAlert', {
  id: { type: DataTypes.UUID, defaultValue: DataTypes.UUIDV4, primaryKey: true },
  orderId: { type: DataTypes.UUID, allowNull: false },
  driverId: { type: DataTypes.UUID, allowNull: false },
  eventId: { type: DataTypes.UUID, allowNull: false },
  status: { type: DataTypes.STRING(20), allowNull: false, defaultValue: 'PENDING' },
  attempts: { type: DataTypes.INTEGER, allowNull: false, defaultValue: 0 },
  nextAttemptAt: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
  leaseUntil: DataTypes.DATE,
  leaseOwner: DataTypes.STRING(100),
  sentAt: DataTypes.DATE,
  expiresAt: { type: DataTypes.DATE, allowNull: false },
  lastError: DataTypes.TEXT,
  createdAt: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
}, { tableName: 'driver_order_alerts', timestamps: false, underscored: true })

DriverOrderAlert.associate = models => {
  DriverOrderAlert.belongsTo(models.Order, { foreignKey: 'orderId', as: 'order' })
  DriverOrderAlert.belongsTo(models.Driver, { foreignKey: 'driverId', as: 'driver' })
}

export default DriverOrderAlert
