
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.ServletException" %>

<%
request.setCharacterEncoding("UTF-8");

String idValue = request.getParameter("id");
String title = request.getParameter("title");
String description = request.getParameter("description");
String status = request.getParameter("status");

if (idValue == null || title == null || status == null) {
    response.sendRedirect("index.jsp?error=invalid");
    return;
}

if (title.trim().isEmpty() || title.trim().length() > 200) {
    response.sendRedirect("index.jsp?error=invalid");
    return;
}

if (!"PENDING".equals(status) && !"COMPLETED".equals(status)) {
    response.sendRedirect("index.jsp?error=invalid");
    return;
}

try {
    int id = Integer.parseInt(idValue);

    String url = "jdbc:postgresql://db:5432/appdb";
    String username = "appuser";
    String password = "apppassword";

    String sql = "UPDATE tasks SET title = ?, description = ?, status = ? WHERE id = ?";

    Class.forName("org.postgresql.Driver");

    try (
        Connection con = DriverManager.getConnection(url, username, password);
        PreparedStatement ps = con.prepareStatement(sql)
    ) {
        ps.setString(1, title.trim());
        ps.setString(2, description);
        ps.setString(3, status);
        ps.setInt(4, id);

        ps.executeUpdate();
    }

    response.sendRedirect("index.jsp?success=updated");

} catch (NumberFormatException e) {
    response.sendRedirect("index.jsp?error=invalid");
} catch (Exception e) {
    throw new ServletException("Unable to update task", e);
}
%>
