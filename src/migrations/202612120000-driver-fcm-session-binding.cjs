'use strict'

module.exports = {
  async up(queryInterface, Sequelize) {
    await queryInterface.sequelize.transaction(async transaction => {
      await queryInterface.addColumn('drivers', 'fcm_session_version', {
        type: Sequelize.INTEGER, allowNull: true,
      }, { transaction })
      await queryInterface.addColumn('drivers', 'fcm_token_updated_at', {
        type: Sequelize.DATE, allowNull: true,
      }, { transaction })

      // Keep the most recently updated owner of each legacy token. Legacy tokens
      // stay unbound until their driver logs in or registers the token again.
      const [duplicates] = await queryInterface.sequelize.query(`
        SELECT COALESCE(SUM(copies - 1), 0)::int AS count FROM (
          SELECT COUNT(*) AS copies FROM drivers
          WHERE fcm_token IS NOT NULL GROUP BY fcm_token HAVING COUNT(*) > 1
        ) AS repeated
      `, { transaction })
      if (duplicates[0].count > 0) {
        console.warn(`Clearing ${duplicates[0].count} duplicate legacy FCM token assignments`)
      }
      await queryInterface.sequelize.query(`
        WITH ranked AS (
          SELECT id, ROW_NUMBER() OVER (
            PARTITION BY fcm_token ORDER BY updated_at DESC, id DESC
          ) AS position
          FROM drivers WHERE fcm_token IS NOT NULL
        )
        UPDATE drivers AS d SET fcm_token = NULL
        FROM ranked AS r WHERE d.id = r.id AND r.position > 1
      `, { transaction })
      await queryInterface.sequelize.query(`
        CREATE UNIQUE INDEX drivers_fcm_token_unique
        ON drivers (fcm_token) WHERE fcm_token IS NOT NULL
      `, { transaction })
    })
  },
  async down(queryInterface) {
    await queryInterface.sequelize.transaction(async transaction => {
      await queryInterface.sequelize.query('DROP INDEX drivers_fcm_token_unique', { transaction })
      await queryInterface.removeColumn('drivers', 'fcm_token_updated_at', { transaction })
      await queryInterface.removeColumn('drivers', 'fcm_session_version', { transaction })
    })
  },
}
