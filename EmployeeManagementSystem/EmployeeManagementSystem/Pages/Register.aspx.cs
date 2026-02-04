using System;
using System.Configuration;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Text;
using System.Web.UI;

namespace EmployeeManagementSystem
{
    public partial class Register : System.Web.UI.Page
    {
        protected void btnRegister_Click(object sender, EventArgs e)
        {
            string username = txtUsername.Text.Trim();
            string password = txtPassword.Text;
            string confirmPassword = txtConfirmPassword.Text;

            // Server-side validation
            if (string.IsNullOrWhiteSpace(username) ||
                string.IsNullOrWhiteSpace(password) ||
                string.IsNullOrWhiteSpace(confirmPassword))
            {
                lblMsg.Text = "All fields are required.";
                return;
            }

            if (password != confirmPassword)
            {
                lblMsg.Text = "Passwords do not match.";
                return;
            }

            // Password strength check (at least 6 chars, one uppercase, one lowercase, one digit)
            if (!System.Text.RegularExpressions.Regex.IsMatch(password, @"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{6,}$"))
            {
                lblMsg.Text = "Password must be at least 6 characters with 1 uppercase, 1 lowercase, and 1 number.";
                return;
            }

            string hash = ComputeHash(password);
            string cs = ConfigurationManager.ConnectionStrings["EMSConn"].ConnectionString;

            using (SqlConnection con = new SqlConnection(cs))
            {
                SqlCommand cmd = new SqlCommand("InsertUser", con);
                cmd.CommandType = System.Data.CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@Username", username);
                cmd.Parameters.AddWithValue("@PasswordHash", hash);

                con.Open();
                try
                {
                    cmd.ExecuteNonQuery();
                    
                    Response.Redirect("Login.aspx?msg=registered");
                }
                catch (SqlException ex)
                {
                    lblMsg.Text = "Username already exists!";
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
