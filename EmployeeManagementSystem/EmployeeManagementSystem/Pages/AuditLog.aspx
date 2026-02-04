<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="AuditLog.aspx.cs" Inherits="EmployeeManagementSystem.AuditLog" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Audit Logs</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="container mt-5">
            <h3 class="mb-4">Employee Deletion Logs</h3>
            <asp:GridView ID="gvAudit" runat="server" CssClass="table table-bordered table-hover table-striped" AutoGenerateColumns="false">
                <Columns>
                    <asp:BoundField DataField="AuditID" HeaderText="Audit ID" />
                    <asp:BoundField DataField="EmployeeID" HeaderText="Employee ID" />
                    <asp:BoundField DataField="DeletedBy" HeaderText="Deleted By" />
                    <asp:BoundField DataField="DeletedAt" HeaderText="Deleted At" DataFormatString="{0:yyyy-MM-dd HH:mm:ss}" />
                </Columns>
            </asp:GridView>
        </div>
    </form>
</body>
</html>
