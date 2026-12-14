
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.ServletException" %>

<%
request.setCharacterEncoding("UTF-8");

String title = request.getParameter("title");
String description = request.getParameter("description");

if (title == null || title.trim().isEmpty()) {
    response.sendRedirect("index.jsp?error=empty");
    return;
}

if (title.trim().length() > 200) {
    response.sendRedirect("index.jsp?error=invalid");
    return;
}

String url = "jdbc:postgresql://db:5432/appdb";
String username = "appuser";
String password = "apppassword";

String sql = "INSERT INTO tasks (title, description) VALUES (?, ?)";

try {
    Class.forName("org.postgresql.Driver");

    try (
        Connection con = DriverManager.getConnection(url, username, password);
        PreparedStatement ps = con.prepareStatement(sql)
    ) {
        ps.setString(1, title.trim());
        ps.setString(2, description);

        ps.executeUpdate();
    }

    response.sendRedirect("index.jsp?success=added");

} catch (Exception e) {
    throw new ServletException("Unable to add task", e);
}
%>
