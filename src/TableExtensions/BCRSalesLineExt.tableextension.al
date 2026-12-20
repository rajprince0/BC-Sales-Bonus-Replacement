tableextension 60500 BCRSalesLineExt extends "Sales Line"
{
    fields
    {
        field(60504; "BCR Original Unit Price"; Decimal)
        {
            Caption = 'Original Unit Price';
            DataClassification = CustomerContent;
            DecimalPlaces = 0 : 5;
            Editable = false;
        }
        field(60505; "BCR Bonus"; Boolean)
        {
            Caption = 'Bonus';
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                if "BCR Bonus" then begin
                    TestField(Type, Type::Item);
                    TestField("No.");
                    if not "BCR Replacement" then
                        if not xRec."BCR Bonus" then
                            "BCR Original Unit Price" := "Unit Price";
                    "BCR Replacement" := false;
                    Validate("Unit Price", 0);
                end else
                    if xRec."BCR Bonus" and not "BCR Replacement" then begin
                        Validate("Unit Price", "BCR Original Unit Price");
                        "BCR Original Unit Price" := 0;
                    end;
            end;
        }
        field(60506; "BCR Replacement"; Boolean)
        {
            Caption = 'Replacement';
            DataClassification = CustomerContent;
            trigger OnValidate()
            begin
                if "BCR Replacement" then begin
                    TestField(Type, Type::Item);
                    TestField("No.");
                    if not "BCR Bonus" then
                        if not xRec."BCR Replacement" then
                            "BCR Original Unit Price" := "Unit Price";
                    "BCR Bonus" := false;
                    Validate("Unit Price", 0);
                end else
                    if xRec."BCR Replacement" and not "BCR Bonus" then begin
                        Validate("Unit Price", "BCR Original Unit Price");
                        "BCR Original Unit Price" := 0;
                    end;
            end;
        }
        modify("Unit Price")
        {
            trigger OnAfterValidate()
            begin
                if ("BCR Bonus" or "BCR Replacement") and ("Unit Price" <> 0) then
                    Error('Unit Price must be zero for Bonus or Replacement items.');
            end;
        }
    }
}
