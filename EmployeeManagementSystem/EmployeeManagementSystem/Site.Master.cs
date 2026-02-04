using System;
using System.Web;

namespace EmployeeManagementSystem
{
    public partial class Site : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {

        }

        protected void btnLogoutConfirmed_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();

            // Clear cookie
            if (Request.Cookies["LoginUser"] != null)
            {
                HttpCookie cookie = new HttpCookie("LoginUser");
                cookie.Expires = DateTime.Now.AddDays(-1);  // Expire it
                Response.Cookies.Add(cookie);
            }

            Response.Redirect("~/Pages/Login.aspx?msg=logout");
        }

    }
}
