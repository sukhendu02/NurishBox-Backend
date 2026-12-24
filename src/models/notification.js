import { DataTypes } from 'sequelize'
import { sequelize } from '../Config/database.js'

// Persistent web inbox item for one user, kitchen, or future admin account.
// Driver notifications keep using their existing inbox during this phase.
const Notification = sequelize.define('Notification', {
  id: {
    type: DataTypes.UUID,
    defaultValue: DataTypes.UUIDV4,
    primaryKey: true,
  },
  // One business event can create an inbox item for several recipients.
  eventId: { type: DataTypes.UUID, allowNull: false },
  eventType: { type: DataTypes.STRING(40), allowNull: false },
  audience: {
    type: DataTypes.STRING(20),
    allowNull: false,
    validate: { isIn: [['USER', 'KITCHEN', 'ADMIN']] },
  },
  // This is a user ID, kitchen ID, or admin ID according to audience.
  recipientId: { type: DataTypes.UUID, allowNull: false },
  title: { type: DataTypes.STRING(120), allowNull: false },
  body: { type: DataTypes.STRING(255), allowNull: false },
  // Safe identifiers and the logical navigation target; no device token or secrets.
  data: { type: DataTypes.JSONB, allowNull: false, defaultValue: {} },
  readAt: { type: DataTypes.DATE, allowNull: true },
  // Clearing hides the row but keeps its event/recipient dedupe record.
  clearedAt: { type: DataTypes.DATE, allowNull: true },
  createdAt: { type: DataTypes.DATE, allowNull: false, defaultValue: DataTypes.NOW },
}, {
  tableName: 'notifications',
  timestamps: false,
  underscored: true,
  indexes: [{
    name: 'notifications_event_audience_recipient_unique',
    unique: true,
    fields: ['event_id', 'audience', 'recipient_id'],
  }],
})

export default Notification
