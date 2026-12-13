import { DataTypes } from 'sequelize'
import { sequelize } from '../Config/database.js'

// Durable event written in the same transaction as its business change.
const NotificationOutbox = sequelize.define('NotificationOutbox', {
  id: { type: DataTypes.UUID, defaultValue: DataTypes.UUIDV4, primaryKey: true },
  eventType: { type: DataTypes.STRING(40), allowNull: false },
  payload: { type: DataTypes.JSONB, allowNull: false },
  dedupeKey: { type: DataTypes.STRING(200), allowNull: false },
  status: { type: DataTypes.STRING(20), allowNull: false, defaultValue: 'PENDING' },
  attempts: { type: DataTypes.INTEGER, allowNull: false, defaultValue: 0 },
  nextAttemptAt: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
  leaseUntil: DataTypes.DATE,
  leaseOwner: DataTypes.STRING(100),
  publishedAt: DataTypes.DATE,
  createdAt: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
  lastError: DataTypes.TEXT,
}, { tableName: 'notification_outbox', timestamps: false, underscored: true })

export default NotificationOutbox
