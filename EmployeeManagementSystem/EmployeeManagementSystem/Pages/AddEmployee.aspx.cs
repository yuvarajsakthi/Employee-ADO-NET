using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Web.UI;

namespace EmployeeManagementSystem
{
    public partial class AddEmployee : System.Web.UI.Page
    {
        string connStr = ConfigurationManager.ConnectionStrings["EMSConn"].ConnectionString;

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            // Check if a file is uploaded
            if (!fuProfileImage.HasFile)
            {
                lblMessage.Text = "Please select a profile image.";
                return;
            }

            // Validate file size (max 5MB)
            if (fuProfileImage.PostedFile.ContentLength > 5 * 1024 * 1024)
            {
                lblMessage.Text = "File size must be less than 5MB.";
                return;
            }

            // Upload folder
            string uploadFolder = Server.MapPath("~/Uploads/");
            if (!Directory.Exists(uploadFolder))
            {
                Directory.CreateDirectory(uploadFolder);
            }

            // Save image to /Uploads and use only the file name in DB
            string fileName = Path.GetFileName(fuProfileImage.FileName);
            string imagePath = uploadFolder + fileName;
            fuProfileImage.SaveAs(imagePath);

            try
            {
                using (SqlConnection conn = new SqlConnection(connStr))
                {
                    SqlCommand cmd = new SqlCommand("InsertEmployee", conn);
                    cmd.CommandType = System.Data.CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@FullName", txtFullName.Text);
                    cmd.Parameters.AddWithValue("@Email", txtEmail.Text);
                    cmd.Parameters.AddWithValue("@Phone", txtPhone.Text);
                    cmd.Parameters.AddWithValue("@Gender", ddlGender.SelectedValue);
                    cmd.Parameters.AddWithValue("@DOB", DateTime.Parse(txtDOB.Text));

                    int departmentId = GetDepartmentId(txtDepartment.Text);
                    cmd.Parameters.AddWithValue("@DepartmentID", departmentId);
                    cmd.Parameters.AddWithValue("@Skills", txtSkills.Text);
                    cmd.Parameters.AddWithValue("@Designation", txtDesignation.Text);
                    cmd.Parameters.AddWithValue("@ProfileImagePath", fileName);

                    conn.Open();
                    cmd.ExecuteNonQuery();

                    ShowToast("Employee Added successfully.!", "success");
                    ClearForm();
                    Response.Redirect("Dashboard.aspx?msg=added-success");

                }
            }
            catch (Exception ex)
            {
                lblMessage.Text = "Error: " + ex.Message;
            }
        }

        private void ShowToast(string message, string type)
        {
            string script = $"showToast('{message}', '{type}');";
            ScriptManager.RegisterStartupScript(this, this.GetType(), Guid.NewGuid().ToString(), script, true);
        }

        private int GetDepartmentId(string departmentName)
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("SELECT DepartmentID FROM Departments WHERE DepartmentName = @name", conn);
                cmd.Parameters.AddWithValue("@name", departmentName);
                conn.Open();
                object result = cmd.ExecuteScalar();

                // Optionally insert department if not exists
                if (result == null)
                {
                    SqlCommand insertCmd = new SqlCommand("INSERT INTO Departments (DepartmentName) OUTPUT INSERTED.DepartmentID VALUES (@name)", conn);
                    insertCmd.Parameters.AddWithValue("@name", departmentName);
                    return Convert.ToInt32(insertCmd.ExecuteScalar());
                }

                return Convert.ToInt32(result);
            }
        }

        private void ClearForm()
        {
            txtFullName.Text = "";
            txtEmail.Text = "";
            txtPhone.Text = "";
            ddlGender.ClearSelection();
            txtDOB.Text = "";
            txtDepartment.Text = "";
            txtSkills.Text = "";
            txtDesignation.Text = "";
        }
    }
}
