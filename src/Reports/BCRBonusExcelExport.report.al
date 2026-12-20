report 60512 "BCR Bonus Excel Export"
{
    Caption = 'Sales Bonus / Replacement Report';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPostReport()
    var
        FilMgt: Codeunit "File Management";
        Recref: RecordRef;
        Tempblob: Codeunit "Temp Blob";
        parameters: Text;
        Outstrm: OutStream;
        Instrm: InStream;
        Filename: Text;
        index: Integer;
    begin
        Clear(Tempblob);
        Clear(Filename);
        Clear(index);
        Filename := 'Sales Bonus or Replacement_' + FORMAT(TODAY, 0, '<Day>_<Month>_<Year4>');
        parameters := Report.RunRequestPage(Report::"BCR Sales Bonus Report");
        if parameters = '' then
            CurrReport.Quit();
        Tempblob.CreateOutStream(Outstrm);
        Report.SaveAs(Report::"BCR Sales Bonus Report", parameters, ReportFormat::Excel, Outstrm);
        Filename := Filename + '.xlsx';
        FilMgt.BLOBExport(Tempblob, Filename, true);
    end;
}
