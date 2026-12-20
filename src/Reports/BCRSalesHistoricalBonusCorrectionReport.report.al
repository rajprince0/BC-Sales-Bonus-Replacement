report 60513 "BCR Sales Bonus Report"
{
    Caption = 'Sales Bonus / Replacement Report';
    DefaultLayout = RDLC;
    RDLCLayout = './Layouts/SalesBonusReplacement.rdl';
    dataset
    {
        dataitem(InvHeader; "Sales Invoice Header")
        {
            DataItemTableView = sorting("No.");
            PrintOnlyIfDetail = true;
            dataitem(InvLine; "Sales Invoice Line")
            {
                DataItemLinkReference = InvHeader;
                DataItemLink = "Document No." = field("No.");
                DataItemTableView = sorting("Document No.", "Line No.") where(Type = const(Item));
                column(CustomerNoOut; InvHeader."Sell-to Customer No.") { }
                column(CustomerName; InvHeader."Sell-to Customer Name") { }
                column(PartNo; InvLine."No.") { }
                column(ProductDescription; InvLine.Description) { }
                column(InvoiceNo; InvHeader."No.") { }
                column(InvoiceDate; InvHeader."Posting Date") { }
                column(LineQty; InvLine.Quantity) { }
                column(SalesManagerName; ManagerName) { }
                column(ShipState; InvHeader."Ship-to County") { }
                column(ReportTitle; TitleText) { }
                column(PeriodText; PeriodCaption) { }
                trigger OnPreDataItem()
                begin
                    if ProductNo <> '' then
                        SetFilter("No.", ProductNo);
                    if BonusSelected then
                        SetRange("BCR Bonus", true)
                    else
                        SetRange("BCR Replacement", true);
                end;
            }
            trigger OnPreDataItem()
            begin
                if CustomerNo <> '' then
                    SetFilter("Sell-to Customer No.", CustomerNo);
                if DateFilterText <> '' then
                    SetFilter("Posting Date", DateFilterText);
                if ManagerCode <> '' then
                    SetFilter("Salesperson Code", ManagerCode);
                if StateFilter <> StateFilter::" " then
                    SetRange("Ship-to County", Format(StateFilter));
            end;

            trigger OnAfterGetRecord()
            begin
                ManagerName := '';
                if "Salesperson Code" <> '' then
                    if Salesperson.Get("Salesperson Code") then
                        ManagerName := Salesperson.Name
                    else
                        ManagerName := "Salesperson Code";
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
                    field(Bonus; BonusSelected)
                    {
                        ApplicationArea = All;
                        Caption = 'Bonus';
                        ToolTip = 'Include posted invoice items marked Bonus.';
                        trigger OnValidate()
                        begin
                            if BonusSelected then
                                ReplacementSelected := false;
                        end;
                    }
                    field(Replacement; ReplacementSelected)
                    {
                        ApplicationArea = All;
                        Caption = 'Replacement';
                        ToolTip = 'Include posted invoice items marked Replacement.';
                        trigger OnValidate()
                        begin
                            if ReplacementSelected then
                                BonusSelected := false;
                        end;
                    }
                    field(CustomerFilter; CustomerNo)
                    {
                        ApplicationArea = All;
                        Caption = 'Customer No.';
                        TableRelation = Customer."No.";
                        ToolTip = 'Open the lookup and search by customer name or number. Leave blank for all customers.';
                    }
                    field(ProductFilter; ProductNo)
                    {
                        ApplicationArea = All;
                        Caption = 'Product No.';
                        TableRelation = Item."No.";
                        ToolTip = 'Open the item lookup and search by description or number.';
                    }
                    field(InvoiceDateFilter; DateFilterText)
                    {
                        ApplicationArea = All;
                        Caption = 'Invoice Date';
                        ToolTip = 'Enter a posting date or range using your regional date format, for example 01/07/2026..16/12/2026 in Australia.';
                        trigger OnValidate()
                        var
                            FilterTokens: Codeunit "Filter Tokens";
                            CheckHeader: Record "Sales Invoice Header";
                        begin
                            if DateFilterText = '' then
                                exit;
                            FilterTokens.MakeDateFilter(DateFilterText);
                            CheckHeader.SetFilter("Posting Date", DateFilterText);
                            DateFilterText := CheckHeader.GetFilter("Posting Date");
                        end;
                    }
                    field(SalesManagerFilter; ManagerCode)
                    {
                        ApplicationArea = All;
                        Caption = 'Sales Manager';
                        TableRelation = "Salesperson/Purchaser".Code;
                        ToolTip = 'Search by name in the lookup to select the salesperson code on posted invoices.';
                    }
                    field(ShipStateFilter; StateFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'State';
                        OptionCaption = ' ,NSW,VIC,QLD,SA,WA,TAS,ACT,NT';
                        ToolTip = 'Specifies the state to filter the report. Leave blank to include all states.';
                    }
                }
            }
        }
    }
    trigger OnPreReport()
    begin
        if BonusSelected = ReplacementSelected then
            Error('Select either Bonus or Replacement.');
        if BonusSelected then
            TitleText := CompanyName() + ' - Sales Bonus Report'
        else
            TitleText := CompanyName() + ' - Sales Replacement Report';
        if DateFilterText = '' then
            PeriodCaption := 'All posting dates'
        else
            PeriodCaption := 'Posting date: ' + DateFilterText;
    end;

    var
        TitleText: Text;
        PeriodCaption: Text;
        Salesperson: Record "Salesperson/Purchaser";
        BonusSelected: Boolean;
        ReplacementSelected: Boolean;
        CustomerNo: Text;
        ProductNo: Text;
        ManagerCode: Text;
        ManagerName: Text;
        DateFilterText: Text;
        StateFilter: Option " ",NSW,VIC,QLD,SA,WA,TAS,ACT,NT;
}
