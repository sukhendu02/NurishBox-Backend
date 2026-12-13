import { DataTypes } from 'sequelize'
import { sequelize } from '../Config/database.js'

// Durable per-driver push state; inboxCreatedAt survives inbox deletion.
const NotificationPushAttempt = sequelize.define('NotificationPushAttempt', {
  id: { type: DataTypes.UUID, defaultValue: DataTypes.UUIDV4, primaryKey: true },
  eventId: { type: DataTypes.UUID, allowNull: false },
  driverId: { type: DataTypes.UUID, allowNull: false },
  status: { type: DataTypes.STRING(20), allowNull: false, defaultValue: 'PENDING' },
  attempts: { type: DataTypes.INTEGER, allowNull: false, defaultValue: 0 },
  nextAttemptAt: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
  leaseUntil: DataTypes.DATE,
  leaseOwner: DataTypes.STRING(100),
  sentAt: DataTypes.DATE,
  inboxCreatedAt: DataTypes.DATE,
  lastError: DataTypes.TEXT,
  createdAt: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
}, { tableName: 'notification_push_attempts', timestamps: false, underscored: true })

NotificationPushAttempt.associate = models => {
  NotificationPushAttempt.belongsTo(models.Driver, { foreignKey: 'driverId', as: 'driver' })
}

export default NotificationPushAttempt
