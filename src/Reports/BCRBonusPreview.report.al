report 70141 "BCR Bonus Preview"
{
    Caption = 'Historical Bonus - Excel Preview and Update';
    ApplicationArea = All;
    UsageCategory = Tasks;
    ProcessingOnly = true;
    Permissions = tabledata "Sales Invoice Line" = rm;

    dataset
    {
        dataitem(InvoiceLine; "Sales Invoice Line")
        {
            DataItemTableView = sorting("Document No.", "Line No.")
                where(Type = const(Item), "Unit Price" = const(0), Quantity = filter(> 0));
            RequestFilterFields = "Document No.", "Posting Date", "Sell-to Customer No.", "No.", "Line No.";

            trigger OnPreDataItem()
            begin
                if (GetFilter("Document No.") = '') and (GetFilter("Posting Date") = '') then
                    Error('Enter an invoice number filter or a posting date range.');
                if RunMode = RunMode::"Excel Preview" then
                    WriteHeadings()
                else
                    if not GuiAllowed() then
                        Error('Run the update interactively to confirm the filters and count.');
            end;

            trigger OnAfterGetRecord()
            var
                Previous: Record "Sales Invoice Line";
                FoundPrevious: Boolean;
                Reason: Text;
            begin
                Reason := EvaluateLine(InvoiceLine, Previous, FoundPrevious);
                Reviewed += 1;
                if RunMode = RunMode::"Excel Preview" then
                    WriteRow(InvoiceLine, Previous, FoundPrevious, Reason);
                if Reason <> '' then
                    exit;
                Eligible += 1;
                if RunMode = RunMode::"Update Bonus" then begin
                    Candidates := InvoiceLine;
                    Candidates.Insert(false);
                    Versions.Add(Format(InvoiceLine.RecordId()), InvoiceLine.SystemRowVersion);
                end;
            end;

            trigger OnPostDataItem()
            begin
                if (RunMode <> RunMode::"Update Bonus") or (Eligible = 0) then
                    exit;
                if not Confirm(ConfirmUpdate, false, Eligible, Reviewed, CompanyName(), InvoiceLine.GetFilters()) then begin
                    Cancelled := true;
                    exit;
                end;
                ApplyBonus();
            end;
        }
    }

    requestpage
    {
        SaveValues = false;
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    field(ProcessingMode; RunMode)
                    {
                        ApplicationArea = All;
                        Caption = 'Processing Mode';
                        ToolTip = 'Export the review workbook or mark eligible posted invoice lines as Bonus after confirmation.';
                    }
                }
            }
        }
    }

    trigger OnPostReport()
    begin
        if Reviewed = 0 then begin
            Message('No positive-quantity, zero-priced item lines matched the filters.');
            exit;
        end;
        if Cancelled then begin
            Message('Update cancelled. No invoice lines were changed.');
            exit;
        end;
        if RunMode = RunMode::"Update Bonus" then begin
            Message('Reviewed: %1\Bonus lines updated: %2\Skipped: %3', Reviewed, Updated, Reviewed - Updated);
            exit;
        end;
        Excel.CreateNewBook('Bonus review');
        Excel.WriteSheet('Bonus review', CompanyName(), UserId());
        Excel.CloseBook();
        Excel.SetFriendlyFilename('BCR Historical Bonus Preview');
        Excel.OpenExcel();
        Message('Lines reviewed: %1\Eligible for bonus: %2\No invoices were changed.', Reviewed, Eligible);
    end;

    local procedure EvaluateLine(CurrentLine: Record "Sales Invoice Line"; var Previous: Record "Sales Invoice Line"; var FoundPrevious: Boolean): Text
    begin
        Clear(Previous);
        FoundPrevious := false;
        if (CurrentLine.Type <> CurrentLine.Type::Item) or (CurrentLine.Quantity <= 0) or (CurrentLine."Unit Price" <> 0) then
            exit('No longer a zero-priced item with positive quantity');
        
        Previous.SetCurrentKey("Document No.", "Line No.");
        Previous.SetRange("Document No.", CurrentLine."Document No.");
        Previous.SetFilter("Line No.", '<%1', CurrentLine."Line No.");
        FoundPrevious := Previous.FindLast();
        exit(ExclusionReason(CurrentLine, Previous, FoundPrevious));
    end;

    local procedure ApplyBonus()
    var
        LiveLine: Record "Sales Invoice Line";
        Previous: Record "Sales Invoice Line";
        FoundPrevious: Boolean;
    begin
        
        LiveLine.LockTable();
        if Candidates.FindSet() then
            repeat
                LiveLine.Get(Candidates."Document No.", Candidates."Line No.");
                if (LiveLine.SystemRowVersion <> Versions.Get(Format(LiveLine.RecordId()))) or
                   (EvaluateLine(LiveLine, Previous, FoundPrevious) <> '') then
                    Error('Invoice %1 line %2 changed. Run the preview again.', Candidates."Document No.", Candidates."Line No.");
                LiveLine."BCR Bonus" := true;
                LiveLine.Modify(false);
                Updated += 1;
            until Candidates.Next() = 0;
    end;

    local procedure ExclusionReason(CurrentLine: Record "Sales Invoice Line"; Previous: Record "Sales Invoice Line"; FoundPrevious: Boolean): Text
    begin
        if CurrentLine."BCR Replacement" then
            exit('Already marked Replacement');
        if CurrentLine."BCR Bonus" then
            exit('Already marked Bonus');
        if CurrentLine."No." = '' then
            exit('Missing item number');
        if not FoundPrevious then
            exit('First line on invoice');
        if Previous.Type <> Previous.Type::Item then
            exit('Previous line is not an item');
        if Previous."No." <> CurrentLine."No." then
            exit('Different previous item');
        
        if Previous.Quantity <= 0 then
            exit('Previous quantity is not positive');
        if Previous."Unit Price" <= 0 then
            exit('Previous unit price is not positive');
        exit('');
    end;

    local procedure WriteHeadings()
    begin
        Excel.NewRow();
        Heading('Invoice No.');
        Heading('Posting Date');
        Heading('Customer No.');
        Heading('Previous Line No.');
        Heading('Line No.');
        Heading('Previous Item No.');
        Heading('Item No.');
        Heading('Previous Qty.');
        Heading('Quantity');
        Heading('Previous Unit Price');
        Heading('Unit Price');
        Heading('Eligible for Bonus');
        Heading('Review Reason');
        Heading('BCR Bonus');
        Heading('BCR Replacement');
        Heading('Previous Type');
        Heading('Previous UOM');
        Heading('UOM');
        Heading('Location');
        Heading('Description');
    end;

    local procedure WriteRow(CurrentLine: Record "Sales Invoice Line"; Previous: Record "Sales Invoice Line"; FoundPrevious: Boolean; Reason: Text)
    var
        PreviousItem: Boolean;
    begin
        PreviousItem := FoundPrevious and (Previous.Type = Previous.Type::Item);
        Excel.NewRow();
        CellText(CurrentLine."Document No.");
        Excel.AddColumn(CurrentLine."Posting Date", false, '', false, false, false, 'yyyy-mm-dd', Excel."Cell Type"::Date);
        CellText(CurrentLine."Sell-to Customer No.");
        CellNumber(Previous."Line No.", FoundPrevious);
        CellNumber(CurrentLine."Line No.", true);
        if PreviousItem then
            CellText(Previous."No.")
        else
            CellText('');
        CellText(CurrentLine."No.");
        CellNumber(Previous.Quantity, PreviousItem);
        CellNumber(CurrentLine.Quantity, true);
        CellNumber(Previous."Unit Price", PreviousItem);
        CellNumber(CurrentLine."Unit Price", true);
        CellText(YesNo(Reason = ''));
        if Reason = '' then
            CellText('Same item immediately after positive-priced line')
        else
            CellText(Reason);
        CellText(YesNo(CurrentLine."BCR Bonus"));
        CellText(YesNo(CurrentLine."BCR Replacement"));
        if FoundPrevious then
            CellText(Format(Previous.Type))
        else
            CellText('');
        CellText(Previous."Unit of Measure Code");
        CellText(CurrentLine."Unit of Measure Code");
        CellText(CurrentLine."Location Code");
        CellText(CurrentLine.Description);
    end;

    local procedure Heading(ValueText: Text)
    begin
        Excel.AddColumn(ValueText, false, '', true, false, false, '', Excel."Cell Type"::Text);
    end;

    local procedure CellText(ValueText: Text)
    begin
        Excel.AddColumn(ValueText, false, '', false, false, false, '', Excel."Cell Type"::Text);
    end;

    local procedure CellNumber(ValueNumber: Decimal; ShowValue: Boolean)
    begin
        if ShowValue then
            Excel.AddColumn(ValueNumber, false, '', false, false, false, 'General', Excel."Cell Type"::Number)
        else
            CellText('');
    end;

    local procedure YesNo(Flag: Boolean): Text
    begin
        if Flag then
            exit('Yes');
        exit('No');
    end;

    var
        Versions: Dictionary of [Text, BigInteger];
        Candidates: Record "Sales Invoice Line" temporary;
        RunMode: Option "Excel Preview","Update Bonus";
        Cancelled: Boolean;
        Updated: Integer;
        ConfirmUpdate: Label 'Mark %1 of %2 reviewed lines as Bonus in %3?\Filters: %4\Continue only if the filters and eligible count match your Excel review.';
        Excel: Record "Excel Buffer" temporary;
        Reviewed: Integer;
        Eligible: Integer;
}
