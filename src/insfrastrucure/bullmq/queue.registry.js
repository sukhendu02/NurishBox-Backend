// Queue names live here so modules never invent their own Redis queue names.
export const QUEUE_NAMES = Object.freeze({
  email: 'email',
  sms: 'sms',
  otp: 'otp',
  invoice: 'invoice',
  notification: 'notification',
  payment: 'payment',
  refund: 'refund',
  system: 'system', // Small internal jobs used to verify the infrastructure.
  test: 'test', // Isolated queue for integration tests; no app worker consumes it.
})

export function isRegisteredQueue(name) {
  return Object.values(QUEUE_NAMES).includes(name)
}
