# Sales Bonus Replacement

Flag an item as bonus or replacement. Check zero price, switching flags, restoring the original price and partial invoicing. Verify matching field IDs carry flags into posted invoice lines. Check the included RDLC report against posted examples. State options are Australian. No historical correction or preview report is included.

Includes the Excel export wrapper. The historical sample duplicates the posted fields, so test independently.

## Sandbox review

Open this folder in VS Code. The manifest assumes BC 26 and runtime 15 because the source manifest was absent. Match versions and IDs to the sandbox, download symbols, build and verify event signatures, permissions and page controls. Test with synthetic data in a clean company. Source draft only, no AL compilation or runtime tests performed.

Use one sample at a time. Some projects intentionally include the same supporting objects. Avoid installing over any existing application. Check redistribution rights for all adapted material before publication. No license is assumed.

## Object inventory

The sample permission set covers custom objects only. Existing Business Central permissions still apply. Review access to posting, email and update reports before assignment. Rebate setup data is read-only in this permission set.

| Type | ID | Name |
|---|---:|---|
| pageextension | 60541 | BCRPSISubformExt |
| pageextension | 60507 | BCRSalesOrderSubformExt |
| report | 60512 | BCR Bonus Excel Export |
| report | 60513 | BCR Sales Bonus Report |
| tableextension | 60535 | BCRSalesInvoiceLineExt |
| tableextension | 60500 | BCRSalesLineExt |
| permissionset | 60909 | BCR SBR 60909 |
