using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace EmployeeManagementSystem.Pages
{
    public partial class Dashboard : Page
    {
        string conStr = System.Configuration.ConfigurationManager.ConnectionStrings["EMSConn"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["Username"] == null)
                Response.Redirect("Login.aspx");

            if (!IsPostBack)
            {
                LoadDepartments();
                BindGrid();
                if (Request.QueryString["msg"] == "login-success")
                    ShowToast("Login successful!", "success");
                else if (Request.QueryString["msg"] == "registered")
                    ShowToast("Registration completed!", "success");
                else if (Request.QueryString["msg"] == "updated")
                    ShowToast("Employee updated successfully.", "info");
                else if (Request.QueryString["msg"] == "added")
                    ShowToast("Employee added successfully.", "success");
                else if (Request.QueryString["msg"] == "deleted")
                    ShowToast("Employee deleted successfully.", "warning");
                else if (Request.QueryString["msg"] == "error")
                    ShowToast("Something went wrong.", "error");
            }

        }

        private void ShowToast(string message, string type)
        {
            string script = $"showToast('{message}', '{type}');";
            ScriptManager.RegisterStartupScript(this, this.GetType(), Guid.NewGuid().ToString(), script, true);
        }

        private void LoadDepartments()
        {
            DataTable dt = new DataTable();
            using (var conn = new SqlConnection(conStr))
            using (var da = new SqlDataAdapter("SELECT DepartmentID, DepartmentName FROM Departments", conn))
                da.Fill(dt);

            ddlDepartments.DataTextField = "DepartmentName";
            ddlDepartments.DataValueField = "DepartmentID";
            ddlDepartments.DataSource = dt;
            ddlDepartments.DataBind();

            ddlDepartments.Items.Insert(0, new ListItem("All Departments", ""));
        }

        private void BindGrid()
        {
            using (var conn = new SqlConnection(conStr))
            using (var cmd = new SqlCommand("GetAllEmployees", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                SqlDataAdapter da = new SqlDataAdapter(cmd);
                DataTable dt = new DataTable();
                da.Fill(dt);

                // Apply search filter
                if (!string.IsNullOrWhiteSpace(txtSearch.Text))
                {
                    string search = txtSearch.Text.Replace("'", "''");
                    DataRow[] filteredRows = dt.Select($"FullName LIKE '%{search}%' OR Email LIKE '%{search}%'");

                    if (filteredRows.Length > 0)
                        dt = filteredRows.CopyToDataTable();
                    else
                        dt = dt.Clone();
                }


                // Apply department filter
                if (!string.IsNullOrWhiteSpace(ddlDepartments.SelectedValue))
                {
                    if (dt.Columns.Contains("DepartmentID"))
                    {
                        DataRow[] filteredRows = dt.Select($"DepartmentID = {ddlDepartments.SelectedValue}");
                        if (filteredRows.Length > 0)
                        {
                            dt = filteredRows.CopyToDataTable();
                        }
                        else
                        {
                            dt.Rows.Clear();
                        }
                    }
                }


                ViewState["GridData"] = dt;
                gvEmployees.DataSource = dt;
                gvEmployees.DataBind();

                lblTotalEmployees.Text = dt.Rows.Count.ToString();
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            BindGrid();
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            txtSearch.Text = "";
            ddlDepartments.SelectedIndex = 0;
            BindGrid();
        }

        protected void FilterChanged(object sender, EventArgs e)
        {
            BindGrid();
        }

        protected void gvEmployees_Sorting(object sender, GridViewSortEventArgs e)
        {
            if (ViewState["GridData"] == null)
                BindGrid();

            DataTable dt = (DataTable)ViewState["GridData"];
            string direction = ViewState["SortDir"] as string ?? "ASC";

            direction = direction == "ASC" ? "DESC" : "ASC";
            ViewState["SortDir"] = direction;

            dt.DefaultView.Sort = $"{e.SortExpression} {direction}";
            gvEmployees.DataSource = dt;
            gvEmployees.DataBind();
        }

        protected void gvEmployees_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "ViewRow")
            {
                int empId = Convert.ToInt32(e.CommandArgument);
                ShowEmployeeDetails(empId);
            }
        }

        private void ShowEmployeeDetails(int id)
        {
            using (var conn = new SqlConnection(conStr))
            using (var cmd = new SqlCommand("GetEmployeeByID", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@EmployeeID", id);
                conn.Open();

                using (var reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        pnlDetails.Controls.Clear();
                        string html = $@"
                            <div class='row'>
                            <div class='col-sm-4 text-center'>
                            <img src='../Uploads/{reader["ProfileImagePath"]}' class='rounded-circle img-fluid' width='120' />
                            </div>
                            <div class='col-sm-8'>
                            <h4>{reader["FullName"]}</h4>
                            <p><strong>Email:</strong> {reader["Email"]}</p>
                            <p><strong>Phone:</strong> {reader["Phone"]}</p>
                            <p><strong>Gender:</strong> {reader["Gender"]}</p>
                            <p><strong>Date of Birth:</strong> {Convert.ToDateTime(reader["DOB"]).ToString("dd MMM yyyy")}</p>
                            <p><strong>Department:</strong> {reader["DepartmentName"]}</p>
                            <p><strong>Designation:</strong> {reader["Designation"]}</p>
                            <p><strong>Skills:</strong> {reader["Skills"]}</p>
                            </div>
                            </div>
                            ";

                        pnlDetails.Controls.Add(new Literal { Text = html });
                        ScriptManager.RegisterStartupScript(this, this.GetType(), "ShowModal", "showViewModal();", true);
                    }
                }
            }
        }

        //protected void btnConfirmDelete_Click(object sender, EventArgs e)
        //{
        //    int id = Convert.ToInt32(hfDeleteEmp.Value);

        //    using (var conn = new SqlConnection(conStr))
        //    using (var cmd = new SqlCommand("SoftDeleteEmployee", conn))
        //    {
        //        cmd.CommandType = CommandType.StoredProcedure;
        //        cmd.Parameters.AddWithValue("@EmployeeID", id);
        //        conn.Open();
        //        cmd.ExecuteNonQuery();
        //    }

        //    BindGrid();
        //    ScriptManager.RegisterStartupScript(this, this.GetType(), "Toast", "showToast('Employee deleted successfully!');", true);
        //}

        protected void btnConfirmDelete_Click(object sender, EventArgs e)
        {
            int id = Convert.ToInt32(hfDeleteEmp.Value);
            string deletedBy = Session["Username"]?.ToString() ?? "System";

            string conStr = ConfigurationManager.ConnectionStrings["EMSConn"].ConnectionString;

            using (SqlConnection conn = new SqlConnection(conStr))
            using (SqlCommand cmd = new SqlCommand())
            {
                cmd.Connection = conn;
                cmd.CommandType = CommandType.Text;
                cmd.CommandText = @"
                    EXEC sp_set_session_context 'DeletedBy', @DeletedBy;
                    DELETE FROM Employees WHERE EmployeeID = @EmployeeID;
                    ";

                cmd.Parameters.AddWithValue("@DeletedBy", deletedBy);
                cmd.Parameters.AddWithValue("@EmployeeID", id);

                conn.Open();
                cmd.ExecuteNonQuery();
            }

            BindGrid();
            ScriptManager.RegisterStartupScript(this, this.GetType(), "Toast", "showToast('Employee deleted successfully!');", true);
        }

    }
}
