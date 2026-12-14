<html>
<head>
    <title>Task Manager</title>
</head>

<body>

    <h1>My Task Manager</h1>

    <!-- Paste the Add Task form here -->

    <form action="add-task.jsp" method="POST">

        <input type="text" name="title"
               placeholder="Enter task title" required>

        <textarea name="description"
                  placeholder="Enter description"></textarea>

        <button type="submit">Add Task</button>

    </form>

</body>
</html>