tableextension 60535 BCRSalesInvoiceLineExt extends "Sales Invoice Line"
{
    fields
    {
        field(60505; "BCR Bonus"; Boolean)
        {
            Caption = 'Bonus';
            DataClassification = CustomerContent;
        }
        field(60506; "BCR Replacement"; Boolean)
        {
            Caption = 'Replacement';
            DataClassification = CustomerContent;
        }
    }
}
