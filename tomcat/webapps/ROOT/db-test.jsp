
<%@ page import="java.sql.*" %>
<html>
<head>
    <title>Database Connection Test</title>
</head>
<body>
    <h1>PostgreSQL Connection Test</h1>

    <%
    String url = "jdbc:postgresql://db:5432/appdb";
    String username = "appuser";
    String password = "apppassword";

    try {
        Class.forName("org.postgresql.Driver");

        Connection con = DriverManager.getConnection(
            url, username, password
        );

        out.println("<h2 style='color:green'>Database Connected Successfully!</h2>");

        out.println("<p>Database: " +
            con.getMetaData().getDatabaseProductName() + "</p>");

        out.println("<p>Version: " +
            con.getMetaData().getDatabaseProductVersion() + "</p>");

        con.close();

    } catch (Exception e) {
        out.println("<h2 style='color:red'>Connection Failed!</h2>");
        out.println("<pre>" + e.getMessage() + "</pre>");
        e.printStackTrace();
    }
    %>
</body>
</html>
