using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace EmployeeManagementSystem
{
    public partial class AuditLog : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindLogs();
            }
        }

        private void BindLogs()
        {
            string conStr = ConfigurationManager.ConnectionStrings["EMSConn"].ConnectionString;
            using (SqlConnection conn = new SqlConnection(conStr))
            {
                SqlDataAdapter da = new SqlDataAdapter("SELECT * FROM EmployeeAudit ORDER BY DeletedAt DESC", conn);
                DataTable dt = new DataTable();
                da.Fill(dt);
                gvAudit.DataSource = dt;
                gvAudit.DataBind();
            }
        }
    }
}
