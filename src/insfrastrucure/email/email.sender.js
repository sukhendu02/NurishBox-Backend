// One transport entry point for all application email. Replace the
// development simulation with a provider when email credentials are ready.
export function validateEmailMessage(payload) {
  if (!payload || typeof payload !== 'object' || Array.isArray(payload)) {
    throw new TypeError('Email payload is required')
  }
  const { to, subject, text, html } = payload
  if (typeof to !== 'string' || !to.trim() ||
      typeof subject !== 'string' || !subject.trim() ||
      !(typeof text === 'string' && text.trim()) &&
      !(typeof html === 'string' && html.trim())) {
    throw new TypeError('Email recipient, subject, and text or HTML body are required')
  }
  return {
    to: to.trim(),
    subject: subject.trim(),
    ...(typeof text === 'string' && text.trim() ? { text } : {}),
    ...(typeof html === 'string' && html.trim() ? { html } : {}),
  }
}

export async function sendEmail(payload) {
  validateEmailMessage(payload)
  if (process.env.NODE_ENV !== 'development') {
    throw new Error('Email provider is not configured')
  }
  // Do not log the recipient or message content.
  console.info('Development email delivery simulated')
  return { simulated: true }
}
