// Shared SMS transport for OTP, order updates, and future messages.
export async function sendSms({ to, message }) {
  if (!to || !message) throw new TypeError('SMS recipient and message are required')
  if (process.env.NODE_ENV !== 'development') {
    throw new Error('SMS provider is not configured')
  }
  console.log(`Development SMS delivery simulated for ****${to.slice(-4)}`)
  return { simulated: true }
}
