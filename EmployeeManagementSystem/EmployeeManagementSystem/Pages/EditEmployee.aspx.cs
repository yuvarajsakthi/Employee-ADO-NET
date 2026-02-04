using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;

namespace EmployeeManagementSystem
{
    public partial class EditEmployee : System.Web.UI.Page
    {
        string connStr = ConfigurationManager.ConnectionStrings["EMSConn"].ConnectionString;
        int employeeId;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!int.TryParse(Request.QueryString["EmployeeID"], out employeeId))
            {
                lblMessage.Text = "Invalid Employee ID.";
                return;
            }

            if (!IsPostBack)
            {
                LoadEmployeeDetails();
            }
        }

        private void LoadEmployeeDetails()
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand(@"
                    SELECT e.*, d.DepartmentName 
                    FROM Employees e 
                    LEFT JOIN Departments d ON e.DepartmentID = d.DepartmentID
                    WHERE EmployeeID = @id", conn);
                cmd.Parameters.AddWithValue("@id", employeeId);
                conn.Open();

                SqlDataReader reader = cmd.ExecuteReader();
                if (reader.Read())
                {
                    txtFullName.Text = reader["FullName"].ToString();
                    txtEmail.Text = reader["Email"].ToString();
                    txtPhone.Text = reader["Phone"].ToString();
                    ddlGender.SelectedValue = reader["Gender"].ToString();
                    txtDOB.Text = Convert.ToDateTime(reader["DOB"]).ToString("yyyy-MM-dd");
                    txtDepartment.Text = reader["DepartmentName"].ToString();
                    txtSkills.Text = reader["Skills"].ToString();
                    txtDesignation.Text = reader["Designation"].ToString();

                    string imagePath = reader["ProfileImagePath"].ToString();
                    imgPreview.ImageUrl = "~/Uploads/" + imagePath;
                }
            }
        }

        protected void btnUpdate_Click(object sender, EventArgs e)
        {
            string imageFileName = Path.GetFileName(imgPreview.ImageUrl);
            if (fuImage.HasFile)
            {
                if (fuImage.PostedFile.ContentLength > 5 * 1024 * 1024)
                {
                    lblMessage.Text = "Image must be under 5MB.";
                    return;
                }

                string uploadPath = Server.MapPath("~/Uploads/");
                if (!Directory.Exists(uploadPath))
                    Directory.CreateDirectory(uploadPath);

                imageFileName = Path.GetFileName(fuImage.FileName);
                fuImage.SaveAs(uploadPath + imageFileName);
            }

            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("UpdateEmployee", conn);
                cmd.CommandType = System.Data.CommandType.StoredProcedure;

                cmd.Parameters.AddWithValue("@EmployeeID", employeeId);
                cmd.Parameters.AddWithValue("@FullName", txtFullName.Text);
                cmd.Parameters.AddWithValue("@Email", txtEmail.Text);
                cmd.Parameters.AddWithValue("@Phone", txtPhone.Text);
                cmd.Parameters.AddWithValue("@Gender", ddlGender.SelectedValue);
                cmd.Parameters.AddWithValue("@DOB", DateTime.Parse(txtDOB.Text));
                cmd.Parameters.AddWithValue("@DepartmentID", GetDepartmentId(txtDepartment.Text));
                cmd.Parameters.AddWithValue("@Skills", txtSkills.Text);
                cmd.Parameters.AddWithValue("@Designation", txtDesignation.Text);
                cmd.Parameters.AddWithValue("@ProfileImagePath", imageFileName);

                conn.Open();
                cmd.ExecuteNonQuery();
                lblMessage.ForeColor = System.Drawing.Color.Green;
                lblMessage.Text = "Employee updated successfully!";
                Response.Redirect("Dashboard.aspx?msg=updated");

            }
        }

        private int GetDepartmentId(string departmentName)
        {
            using (SqlConnection conn = new SqlConnection(connStr))
            {
                SqlCommand cmd = new SqlCommand("SELECT DepartmentID FROM Departments WHERE DepartmentName = @name", conn);
                cmd.Parameters.AddWithValue("@name", departmentName);
                conn.Open();
                object result = cmd.ExecuteScalar();

                if (result == null)
                {
                    SqlCommand insertCmd = new SqlCommand("INSERT INTO Departments (DepartmentName) OUTPUT INSERTED.DepartmentID VALUES (@name)", conn);
                    insertCmd.Parameters.AddWithValue("@name", departmentName);
                    return Convert.ToInt32(insertCmd.ExecuteScalar());
                }

                return Convert.ToInt32(result);
            }
        }
    }
}
