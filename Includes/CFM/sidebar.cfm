<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Document</title>
    <link href="../Assets/CSS/Admin.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="../CSS/bootstrap.min" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css" rel="stylesheet">
    <script src="../JS/bootstrap.bundle.min"></script>
    <script src="../JS/jquery.min"></script>
    <style>
        #sidebar {
            height: 100vh;
            width: 240px;
            background-color: #34495e;
            position: fixed;
            top: 56px;
            left: 0;
            transition: all 0.3s;
            padding-top: 20px;
            overflow-x: hidden;
            color: #ecf0f1;
        }
        #sidebar.collapsed {
            width: 70px;
        }

        #sidebar ul {
            padding: 0;
            list-style: none;
            margin-top: 20px;
        }

        #sidebar ul li {
            padding: 15px 25px;
            text-align: left;
            color: white;
            text-decoration: none;
            display: flex;
            align-items: center;
            gap: 15px;
            font-size: 16px;
            cursor: pointer;
            transition: background-color 0.3s, padding 0.3s;
        }

        #sidebar ul li:hover {
            background-color: #1abc9c;
            padding-left: 35px;
        }

        #sidebar i {
            font-size: 20px;
        }

        #sidebar.collapsed span {
            display: none;
        }

        #toggle-btn {
            background: none;
            border: none;
            color: white;
            font-size: 20px;
            margin: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
        }

        .nav li.active {
            background-color: #117563;
        }

        .logout-btn {
            width: 100%;
            background-color: transparent;
            border: none;
            color: white;
            text-align: left;
            padding: 12px 25px;
            font-size: 16px;
            cursor: pointer;
            border-radius: 4px;
            transition: background-color 0.3s, box-shadow 0.3s;
        }

        .logout-btn:hover {
            background-color: #c0392b;
            box-shadow: 0 4px 10px rgba(0, 0, 0, 0.1);
        }

        .logout-btn i {
            margin-right: 10px;
        }
    </style>
</head>

<body>
    <div id="sidebar" class="collapsed">
        <button id="toggle-btn">
            <i class="fas fa-bars"></i>
        </button>
        <ul class="nav flex-column">
            <li id="navOverview"><i class="bi bi-bar-chart-line sidebarLinks"></i> <span>Overview</span></li>
            <li id="navPosts"><i class="bi bi-postcard sidebarLinks"></i> <span>Posts</span></li>
            <li id="navCategories"><i class="bi bi-collection sidebarLinks"></i> <span>Categories</span></li>
            <form method="POST">
                <button type="submit" name="logout" class="logout-btn">
                    <i class="fas fa-sign-out-alt"></i> <span>Logout</span>
                </button>
            </form>
        </ul>
    </div>
    <script>
        $("#navOverview").on("click", function () {
            window.location.href = "overview.cfm";
        });
        
        $("#navPosts").on("click", function () {
            window.location.href = "posts.cfm";
        });

        $("#navCategories").on("click", function () {
            window.location.href = "category.cfm";
        });
    </script>
</body>
</html>