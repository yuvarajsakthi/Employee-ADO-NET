using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Text;
using System.Web;
using System.Web.UI;

namespace EmployeeManagementSystem
{
    public partial class Login : System.Web.UI.Page
    {

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Request.QueryString["msg"] == "registered")
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "showToast", "showToast('Registered Successfully! Please login.');", true);
            }
            string msg = Request.QueryString["msg"];
            if (msg == "logout")
            {
                ScriptManager.RegisterStartupScript(this, GetType(), "LogoutToast", "showToast('Logged out successfully');", true);
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text;
            string hash = ComputeHash(password);

            string cs = ConfigurationManager.ConnectionStrings["EMSConn"].ConnectionString;

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand("ValidateUserLogin", con);
                cmd.CommandType = System.Data.CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@Username", username);
                cmd.Parameters.AddWithValue("@PasswordHash", hash);

                con.Open();
                SqlDataReader reader = cmd.ExecuteReader();
                if (reader.Read())
                {
                    // After successful login
                    Session["Username"] = txtUsername.Text;

                    // Set persistent cookie for 7 days
                    HttpCookie loginCookie = new HttpCookie("LoginUser");
                    loginCookie.Value = txtUsername.Text;
                    loginCookie.Expires = DateTime.Now.AddDays(7); 
                    Response.Cookies.Add(loginCookie);

                    // Redirect to dashboard
                    Response.Redirect("Dashboard.aspx?msg=login-success");

                }
                else
                {
                    lblMsg.Text = "Invalid login credentials!";
                }
            }
        }

        private string ComputeHash(string input)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(input));
                return Convert.ToBase64String(bytes);
            }
        }
    }
}
