<%@ Page Title="Dashboard" Language="C#" AutoEventWireup="true"
    CodeBehind="Dashboard.aspx.cs"
    Inherits="EmployeeManagementSystem.Pages.Dashboard"
    MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet" />
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

    <div class="row mb-4">
        <div class="col-md-6">
            <h2 class="mb-4">Welcome, <%= Session["Username"] %> 👋</h2>
            <p>
                Total Employees:
                <asp:Label ID="lblTotalEmployees" runat="server" CssClass="fw-bold text-primary" />
            </p>
            <a href="AddEmployee.aspx" class="btn btn-success">
                <span class="me-1">+</span> Add Employee
            </a>

        </div>
        <div class="col-md-6 text-md-end align-self-center">
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control d-inline me-2" Width="200px" Placeholder="Search..." />
            <asp:DropDownList ID="ddlDepartments" runat="server"
                CssClass="form-select d-inline me-2" Width="200px"
                AutoPostBack="true" OnSelectedIndexChanged="FilterChanged">
                <asp:ListItem Value="">All Departments</asp:ListItem>
            </asp:DropDownList>

            <asp:Button ID="btnSearch" runat="server" Text="Search" CssClass="btn btn-primary me-2" OnClick="btnSearch_Click" />
            <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn btn-secondary" OnClick="btnClear_Click" />
        </div>
    </div>

    <asp:HiddenField ID="hfDeleteEmployeeID" runat="server" />

    <asp:GridView ID="gvEmployees" runat="server" AutoGenerateColumns="False" CssClass="table table-bordered table-hover"
        DataKeyNames="EmployeeID" AllowSorting="True" OnSorting="gvEmployees_Sorting" OnRowCommand="gvEmployees_RowCommand">
        <Columns>
            <asp:TemplateField HeaderText="Photo">
                <ItemTemplate>
                    <asp:Image ID="img" runat="server" CssClass="rounded-circle" Width="50" Height="50"
                        ImageUrl='<%# "~/Uploads/" + Eval("ProfileImagePath") %>' />
                </ItemTemplate>
            </asp:TemplateField>
            <asp:BoundField DataField="FullName" HeaderText="Name" SortExpression="FullName" />
            <asp:BoundField DataField="Email" HeaderText="Email" SortExpression="Email" />
            <asp:BoundField DataField="DepartmentName" HeaderText="Department" SortExpression="DepartmentName" />
            <asp:BoundField DataField="Designation" HeaderText="Designation" SortExpression="Designation" />
            <asp:TemplateField HeaderText="Actions">
                <ItemTemplate>
                    <asp:Button ID="btnView" runat="server" Text="View" CommandName="ViewRow"
                        CommandArgument='<%# Eval("EmployeeID") %>' CssClass="btn btn-sm btn-info me-1" />
                    <asp:HyperLink ID="lnkEdit" runat="server" NavigateUrl='<%# Eval("EmployeeID", "~/Pages/EditEmployee.aspx?EmployeeID={0}") %>' CssClass="btn btn-warning btn-sm me-1">Edit</asp:HyperLink>
                    <asp:Button ID="btnDelete" runat="server" Text="Delete" CssClass="btn btn-sm btn-danger"
                        OnClientClick='<%# "showDeleteModal(" + Eval("EmployeeID") + "); return false;" %>' />
                </ItemTemplate>
            </asp:TemplateField>
        </Columns>
    </asp:GridView>

    <!-- Delete Modal -->
    <div class="modal fade" id="deleteModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content p-3">
                <div class="modal-header">
                    <h5>Confirm Deletion</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" />
                </div>
                <div class="modal-body">Are you sure to delete this employee?</div>
                <div class="modal-footer">
                    <asp:HiddenField ID="hfDeleteEmp" runat="server" />
                    <asp:Button ID="btnConfirmDelete" runat="server" CssClass="btn btn-danger" Text="Yes, Delete" OnClick="btnConfirmDelete_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- View Modal -->
    <div class="modal fade" id="viewModal" tabindex="-1">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content p-3">
                <div class="modal-header">
                    <h5 class="modal-title">Employee Details</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" />
                </div>
                <div class="modal-body">
                    <asp:Panel ID="pnlDetails" runat="server"></asp:Panel>
                </div>
            </div>
        </div>
    </div>

    <script>
        function showDeleteModal(id) {
            $('#<%= hfDeleteEmp.ClientID %>').val(id);
            new bootstrap.Modal(document.getElementById('deleteModal')).show();
        }
        function showViewModal() {
            new bootstrap.Modal(document.getElementById('viewModal')).show();
        }
        function showToast(msg) {
            let toast = $('<div class="toast align-items-center text-white bg-success border-0 position-fixed bottom-0 end-0 m-3"><div class="d-flex"><div class="toast-body">' + msg + '</div><button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"/></div></div>');
            $('body').append(toast);
            bootstrap.Toast.getOrCreateInstance(toast[0]).show();
            setTimeout(() => toast.remove(), 4000);
        }
    </script>
</asp:Content>
