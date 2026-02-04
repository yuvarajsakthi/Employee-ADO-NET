<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="EmployeeManagementSystem.Register" MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <h3 class="mb-4 text-center">Create an Account</h3>
    <asp:ValidationSummary ID="vsSummary" runat="server" CssClass="text-danger mb-3" />

    <div class="form-group">
        <asp:Label runat="server" Text="Username" />
        <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" />
        <asp:RequiredFieldValidator ID="rfvUsername" runat="server" ControlToValidate="txtUsername"
            ErrorMessage="Username is required" CssClass="text-danger" Display="Dynamic" />
    </div>

    <div class="form-group">
        <asp:Label runat="server" Text="Password" />
        <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" />
        <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword"
            ErrorMessage="Password is required" CssClass="text-danger" Display="Dynamic" />
        <asp:RegularExpressionValidator ID="revPassword" runat="server" ControlToValidate="txtPassword"
            ErrorMessage="Password must be at least 6 characters with 1 uppercase, 1 lowercase, and 1 number."
            CssClass="text-danger" Display="Dynamic"
            ValidationExpression="^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{6,}$" />
    </div>

    <div class="form-group">
        <asp:Label runat="server" Text="Confirm Password" />
        <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="form-control" TextMode="Password" />
        <asp:RequiredFieldValidator ID="rfvConfirmPassword" runat="server" ControlToValidate="txtConfirmPassword"
            ErrorMessage="Confirm Password is required" CssClass="text-danger" Display="Dynamic" />
        <asp:CompareValidator ID="cvPasswords" runat="server" ControlToCompare="txtPassword" ControlToValidate="txtConfirmPassword"
            ErrorMessage="Passwords do not match" CssClass="text-danger" Display="Dynamic" />
    </div>

    <asp:Button ID="btnRegister" runat="server" Text="Register" CssClass="btn btn-primary" OnClick="btnRegister_Click" />
    <div class="text-center mt-2">
        <a href="Login.aspx" class="text-decoration-none">Already have an account? Login</a>
    </div>
    <asp:Label ID="lblMsg" runat="server" CssClass="text-danger mt-2" />

</asp:Content>
