
<%@ page import="java.sql.*" %>
<%@ page import="javax.servlet.ServletException" %>

<%
String idValue = request.getParameter("id");

if (idValue == null) {
    response.sendRedirect("index.jsp?error=invalid");
    return;
}

try {
    int id = Integer.parseInt(idValue);

    String url = "jdbc:postgresql://db:5432/appdb";
    String username = "appuser";
    String password = "apppassword";

    String sql = "DELETE FROM tasks WHERE id = ?";

    Class.forName("org.postgresql.Driver");

    try (
        Connection con = DriverManager.getConnection(url, username, password);
        PreparedStatement ps = con.prepareStatement(sql)
    ) {
        ps.setInt(1, id);
        ps.executeUpdate();
    }

    response.sendRedirect("index.jsp?success=deleted");

} catch (NumberFormatException e) {
    response.sendRedirect("index.jsp?error=invalid");
} catch (Exception e) {
    throw new ServletException("Unable to delete task", e);
}
%>
