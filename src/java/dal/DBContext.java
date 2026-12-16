package dal;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBContext {
    protected Connection connection;

    public DBContext() {
        try {
            // Edit URL, user, and password to match your SQL Server configuration
            String url = "jdbc:sqlserver://localhost:1433;databaseName=LuxeDrive;encrypt=false";
            String user = "sa";
            String password = "123";
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            connection = DriverManager.getConnection(url, user, password);
        } catch (ClassNotFoundException | SQLException ex) {
            System.out.println("Error connecting to database: " + ex.getMessage());
        }
    }
}
