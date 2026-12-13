import { DataTypes } from 'sequelize'
import { sequelize } from '../Config/database.js'

// Persistent driver inbox item. Clearing it does not remove push dedupe state.
const DriverNotification = sequelize.define('DriverNotification', {
  id: { type: DataTypes.UUID, defaultValue: DataTypes.UUIDV4, primaryKey: true },
  driverId: { type: DataTypes.UUID, allowNull: false },
  eventId: { type: DataTypes.UUID, allowNull: false },
  type: { type: DataTypes.STRING(40), allowNull: false },
  title: { type: DataTypes.STRING(120), allowNull: false },
  body: { type: DataTypes.STRING(255), allowNull: false },
  data: { type: DataTypes.JSONB, allowNull: false },
  readAt: DataTypes.DATE,
  createdAt: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
}, { tableName: 'driver_notifications', timestamps: false, underscored: true })

DriverNotification.associate = models => {
  DriverNotification.belongsTo(models.Driver, { foreignKey: 'driverId', as: 'driver' })
}

export default DriverNotification
