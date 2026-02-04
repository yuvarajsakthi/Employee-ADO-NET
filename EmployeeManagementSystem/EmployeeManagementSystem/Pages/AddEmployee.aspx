<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="AddEmployee.aspx.cs" Inherits="EmployeeManagementSystem.AddEmployee" MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="mb-4">Add New Employee</h2>

    <asp:Label ID="lblMessage" runat="server" CssClass="text-success" />

    <div class="row g-3">
        <div class="col-md-6">
            <asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" Placeholder="Full Name" />
        </div>
        <div class="col-md-6">
            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" Placeholder="Email" />
        </div>
        <div class="col-md-6">
            <asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" Placeholder="Phone" />
        </div>
        <div class="col-md-6">
            <asp:DropDownList ID="ddlGender" runat="server" CssClass="form-control">
                <asp:ListItem Text="Select Gender" />
                <asp:ListItem Text="Male" />
                <asp:ListItem Text="Female" />
                <asp:ListItem Text="Other" />
            </asp:DropDownList>
        </div>
        <div class="col-md-6">
            <asp:TextBox ID="txtDOB" runat="server" CssClass="form-control" TextMode="Date" />
        </div>
        <div class="col-md-6">
            <asp:TextBox ID="txtDepartment" runat="server" CssClass="form-control" Placeholder="Department" />
        </div>
        <div class="col-md-6">
            <asp:TextBox ID="txtSkills" runat="server" CssClass="form-control" Placeholder="Skills (comma-separated)" />
        </div>
        <div class="col-md-6">
            <asp:TextBox ID="txtDesignation" runat="server" CssClass="form-control" Placeholder="Designation" />
        </div>
        <div class="col-md-6">
            <asp:FileUpload ID="fuProfileImage" runat="server" CssClass="form-control" />
        </div>
        <div class="col-md-12">
            <asp:Button ID="btnSubmit" runat="server" CssClass="btn btn-primary" Text="Add Employee" OnClick="btnSubmit_Click" />
        </div>
    </div>
</asp:Content>
