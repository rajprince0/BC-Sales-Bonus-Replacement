pageextension 60507 BCRSalesOrderSubformExt extends "Sales Order Subform"
{
    layout
    {
        addafter(Quantity)
        {
            field("BCR Bonus"; Rec."BCR Bonus")
            {
                ApplicationArea = All;
                Caption = 'Bonus';
                ToolTip = 'Specifies whether the item is provided as a bonus. Selecting this field sets the unit price to zero.';
                trigger OnValidate()
                begin
                    CurrPage.Update(true);
                end;
            }
            field("BCR Replacement"; Rec."BCR Replacement")
            {
                ApplicationArea = All;
                Caption = 'Replacement';
                ToolTip = 'Specifies whether the item is provided as a replacement. Selecting this field sets the unit price to zero.';
                trigger OnValidate()
                begin
                    CurrPage.Update(true);
                end;
            }
        }
    }
}
