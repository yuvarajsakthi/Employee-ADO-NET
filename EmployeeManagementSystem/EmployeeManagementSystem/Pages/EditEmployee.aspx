<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="EditEmployee.aspx.cs" Inherits="EmployeeManagementSystem.EditEmployee"
    MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <h2>Edit Employee</h2>

    <asp:Label ID="lblMessage" runat="server" ForeColor="Red" /><br /><br />

    <table class="table">
        <tr>
            <td>Full Name:</td>
            <td><asp:TextBox ID="txtFullName" runat="server" CssClass="form-control" /></td>
        </tr>
        <tr>
            <td>Email:</td>
            <td><asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" /></td>
        </tr>
        <tr>
            <td>Phone:</td>
            <td><asp:TextBox ID="txtPhone" runat="server" CssClass="form-control" /></td>
        </tr>
        <tr>
            <td>Gender:</td>
            <td>
                <asp:DropDownList ID="ddlGender" runat="server" CssClass="form-control">
                    <asp:ListItem Text="Male" Value="Male" />
                    <asp:ListItem Text="Female" Value="Female" />
                    <asp:ListItem Text="Other" Value="Other" />
                </asp:DropDownList>
            </td>
        </tr>
        <tr>
            <td>Date of Birth:</td>
            <td><asp:TextBox ID="txtDOB" runat="server" CssClass="form-control" TextMode="Date" /></td>
        </tr>
        <tr>
            <td>Department:</td>
            <td><asp:TextBox ID="txtDepartment" runat="server" CssClass="form-control" /></td>
        </tr>
        <tr>
            <td>Skills:</td>
            <td><asp:TextBox ID="txtSkills" runat="server" CssClass="form-control" /></td>
        </tr>
        <tr>
            <td>Designation:</td>
            <td><asp:TextBox ID="txtDesignation" runat="server" CssClass="form-control" /></td>
        </tr>
        <tr>
            <td>Profile Image:</td>
            <td>
                <asp:FileUpload ID="fuImage" runat="server" />
                <br />
                <asp:Image ID="imgPreview" runat="server" Width="100" Height="100" />
            </td>
        </tr>
    </table>

    <asp:Button ID="btnUpdate" runat="server" CssClass="btn btn-primary" Text="Update" OnClick="btnUpdate_Click" />
</asp:Content>
