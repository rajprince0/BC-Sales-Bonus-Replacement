pageextension 60541 BCRPSISubformExt extends "Posted Sales Invoice Subform"
{
    layout
    {
        addbefore(Quantity)
        {
            field("BCR Bonus"; Rec."BCR Bonus")
            {
                ApplicationArea = All;
                Caption = 'Bonus';
                Editable = false;
                ToolTip = 'Specifies whether the posted item was provided as a bonus.';
            }
            field("BCR Replacement"; Rec."BCR Replacement")
            {
                ApplicationArea = All;
                Caption = 'Replacement';
                Editable = false;
                ToolTip = 'Specifies whether the posted item was provided as a replacement.';
            }
        }
    }
}
