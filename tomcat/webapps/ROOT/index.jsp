
<%@ page import="java.sql.*" %>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>
<%
String url = "jdbc:postgresql://db:5432/appdb";
String username = "appuser";
String password = "apppassword";

int total = 0;
int completed = 0;
int pending = 0;
String errorMessage = null;

try {
    Class.forName("org.postgresql.Driver");

    try (Connection con = DriverManager.getConnection(url, username, password);
         Statement stmt = con.createStatement();
         ResultSet rs = stmt.executeQuery(
             "SELECT * FROM tasks ORDER BY id DESC")) {

        StringBuilder taskRows = new StringBuilder();

        while (rs.next()) {
            total++;

            int id = rs.getInt("id");
            String title = rs.getString("title");
            String description = rs.getString("description");
            String status = rs.getString("status");

            if ("COMPLETED".equals(status)) {
                completed++;
            } else {
                pending++;
            }

            taskRows.append("<tr>");

            taskRows.append("<td>").append(id).append("</td>");

            taskRows.append("<td>")
                    .append(escapeHtml(title))
                    .append("</td>");

            taskRows.append("<td>")
                    .append(escapeHtml(description))
                    .append("</td>");

            taskRows.append("<td><span class='status ")
                    .append("COMPLETED".equals(status) ? "done" : "waiting")
                    .append("'>")
                    .append(escapeHtml(status))
                    .append("</span></td>");

            taskRows.append("<td>")
                    .append("<form action='update-task.jsp' method='POST' class='action-form'>")
                    .append("<input type='hidden' name='id' value='").append(id).append("'>")
                    .append("<input type='hidden' name='title' value='").append(escapeHtml(title)).append("'>")
                    .append("<input type='hidden' name='description' value='").append(escapeHtml(description)).append("'>")
                    .append("<select name='status'>")
                    .append("<option value='PENDING' ")
                    .append("PENDING".equals(status) ? "selected" : "")
                    .append(">Pending</option>")
                    .append("<option value='COMPLETED' ")
                    .append("COMPLETED".equals(status) ? "selected" : "")
                    .append(">Completed</option>")
                    .append("</select>")
                    .append("<button type='submit' class='update-btn'>Update</button>")
                    .append("</form>")

                    .append("<form action='delete-task.jsp' method='POST' class='action-form' ")
                    .append("onsubmit=\"return confirm('Delete this task?');\">")
                    .append("<input type='hidden' name='id' value='").append(id).append("'>")
                    .append("<button type='submit' class='delete-btn'>Delete</button>")
                    .append("</form>")
                    .append("</td>");

            taskRows.append("</tr>");
        }

        request.setAttribute("taskRows", taskRows.toString());
    }

} catch (Exception e) {
    errorMessage = e.getMessage();
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>My Task Manager</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #f4f6fb;
            color: #253047;
        }

        .container {
            max-width: 1150px;
            margin: 40px auto;
            padding: 20px;
        }

        h1 {
            color: #1e293b;
        }

        .subtitle {
            color: #64748b;
        }

        .stats {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 20px;
            margin: 25px 0;
        }

        .stat-card, .panel {
            background: white;
            padding: 22px;
            border-radius: 12px;
            box-shadow: 0 3px 12px rgba(0,0,0,0.05);
        }

        .stat-card h2 {
            margin: 5px 0;
            font-size: 30px;
        }

        .blue { color: #2563eb; }
        .orange { color: #d97706; }
        .green { color: #16a34a; }

        input, textarea, select {
            width: 100%;
            padding: 11px;
            margin: 8px 0 15px;
            border: 1px solid #cbd5e1;
            border-radius: 7px;
            font-size: 14px;
        }

        textarea {
            resize: vertical;
            min-height: 75px;
        }

        button {
            padding: 10px 16px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            color: white;
            font-weight: bold;
        }

        .add-btn {
            background: #2563eb;
        }

        .update-btn {
            background: #0d9488;
        }

        .delete-btn {
            background: #dc2626;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
            background: white;
        }

        th, td {
            text-align: left;
            padding: 13px;
            border-bottom: 1px solid #e2e8f0;
        }

        th {
            background: #f1f5f9;
        }

        .status {
            padding: 5px 9px;
            border-radius: 15px;
            font-size: 12px;
            font-weight: bold;
        }

        .done {
            background: #dcfce7;
            color: #15803d;
        }

        .waiting {
            background: #fef3c7;
            color: #b45309;
        }

        .action-form {
            display: inline-block;
            margin: 2px;
            vertical-align: middle;
        }

        .action-form select {
            width: auto;
            margin: 0;
        }

        .empty {
            text-align: center;
            padding: 30px;
            color: #64748b;
        }

        .error {
            color: #dc2626;
            padding: 12px;
            background: #fee2e2;
            border-radius: 7px;
        }

        @media(max-width: 750px) {
            .stats {
                grid-template-columns: 1fr;
            }

            .panel {
                overflow-x: auto;
            }

            table {
                min-width: 750px;
            }
        }
    </style>
</head>

<body>

<div class="container">

    <h1>My Task Manager</h1>
    <p class="subtitle">Manage your daily tasks in one place.</p>

    <% if (errorMessage != null) { %>
        <p class="error">
            Database error: <%= escapeHtml(errorMessage) %>
        </p>
    <% } %>

    <div class="stats">

        <div class="stat-card">
            <p>Total Tasks</p>
            <h2 class="blue"><%= total %></h2>
        </div>

        <div class="stat-card">
            <p>Pending Tasks</p>
            <h2 class="orange"><%= pending %></h2>
        </div>

        <div class="stat-card">
            <p>Completed Tasks</p>
            <h2 class="green"><%= completed %></h2>
        </div>

    </div>

    <div class="panel">

        <h2>Add New Task</h2>

        <form action="add-task.jsp" method="POST">

            <label>Task Title</label>
            <input type="text" name="title"
                   placeholder="Enter task title"
                   maxlength="200" required>

            <label>Description</label>
            <textarea name="description"
                      placeholder="Enter task description"></textarea>

            <button type="submit" class="add-btn">
                + Add Task
            </button>

        </form>

    </div>

    <br>

    <div class="panel">

        <h2>My Tasks</h2>

        <% if (total == 0 && errorMessage == null) { %>

            <div class="empty">
                No tasks available. Add your first task!
            </div>

        <% } else { %>

            <table>

                <tr>
                    <th>ID</th>
                    <th>Title</th>
                    <th>Description</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>

                <%= request.getAttribute("taskRows") == null
                    ? "" : request.getAttribute("taskRows") %>

            </table>

        <% } %>

    </div>

</div>

</body>
</html>
