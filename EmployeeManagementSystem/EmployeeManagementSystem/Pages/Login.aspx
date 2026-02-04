<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="EmployeeManagementSystem.Login" MasterPageFile="~/Site.Master" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    <div class="container mt-5 col-md-6">
        <h3 class="mb-4 text-center">Login</h3>
        <asp:Label ID="lblMsg" runat="server" ForeColor="Red" />
        <div class="form-group mb-3">
            <asp:TextBox ID="txtUsername" runat="server" CssClass="form-control" placeholder="Username" />
        </div>
        <div class="form-group mb-3">
            <asp:TextBox ID="txtPassword" runat="server" CssClass="form-control" TextMode="Password" placeholder="Password" />
        </div>
        <asp:Button ID="btnLogin" runat="server" Text="Login" CssClass="btn btn-primary w-100" OnClick="btnLogin_Click" />
        <div class="text-center mt-2">
            <a href="Register.aspx" class="text-decoration-none">Don't have an account? Register</a>
        </div>
    </div>
    <script>
        function showToast(message) {
            const toast = document.createElement("div");
            toast.className = "toast align-items-center text-bg-success border-0 show";
            toast.style.position = "fixed";
            toast.style.bottom = "20px";
            toast.style.right = "20px";
            toast.style.zIndex = "9999";
            toast.innerHTML = `
            <div class="d-flex">
                <div class="toast-body">${message}</div>
                <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast" aria-label="Close"></button>
            </div>`;
            document.body.appendChild(toast);
            setTimeout(() => toast.remove(), 4000);
        }
    </script>

</asp:Content>
