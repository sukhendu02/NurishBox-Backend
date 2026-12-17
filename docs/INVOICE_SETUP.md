# Invoice setup

The customer can download an invoice from the order detail page after delivery. The endpoint is `GET /api/v1/order/:orderId/invoice`. It requires customer authentication, checks order ownership, and uses the existing invoice download rate limit. One invoice snapshot and number are created per order; later downloads reuse that snapshot.

## Replace the test issuer details

Set these on the server before sending real customer invoices:

```env
INVOICE_ISSUER_NAME=Your legal business name
INVOICE_ISSUER_ADDRESS=Your full business address and state
INVOICE_ISSUER_PHONE=Your business phone number
INVOICE_FSSAI_NUMBER=Your applicable FSSAI licence or registration number
```

Until configured, the PDF uses **Nurishbox**, **1, Shanti Niketan A-sector, Govindpura, Bhopal 462023**, **9999999999 (TEST)**, and **123456789 (TEST)**. The nine digit FSSAI value is test data; FSSAI requires a real 14 digit licence or registration number on food invoices and receipts. The route stays available for testing. Issuer values are copied into each invoice when it is first created, so setting them later does not alter an existing invoice. Use a new delivered test order after updating the values. [FSSAI FAQ](https://fssai.gov.in/upload/uploadfiles/files/FAQs_Licensing_Registration_26_07_2022.pdf#page=16).

NurishBox currently says it is not GST registered. This PDF does not show GST or a GSTIN. Do not add GST charges until registration and the invoice rules have been reviewed. FSSAI requires the applicable licence or registration number on food invoices and receipts. [CGST Act section 32](https://cbic-gst.gov.in/pdf/CGST-Act-Updated-30092020.pdf#page=63), [FSSAI order](https://www.fssai.gov.in/docs/whatsnew/advisories-orders/6156936ac80bbOrder_License_Number_Print_01_10_2021.pdf).

## Still needed for the complete invoice module

- Add the logo and signature image when supplied. The current grayscale layout leaves signature space and uses no blank underlines.
- Add durable PDF storage and the invoice worker before automatic generation or email. Current downloads render the PDF from the saved invoice snapshot.
- If GST registration later applies, add the required tax fields and a compliant invoice number series before issuing GST tax invoices.
