using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data.SqlClient;
using System.Linq;
using System.Web;

namespace EmployeeManagementSystem.App_Code
{
    public static class DBHelper
    {
        private static string connStr = ConfigurationManager.ConnectionStrings["EMSConn"].ConnectionString;

        public static SqlConnection GetConnection()
        {
            return new SqlConnection(connStr);
        }
    }

}