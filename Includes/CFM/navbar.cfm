<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Document</title>
    <link href="../Assets/CSS/Admin.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/css/bootstrap.min.css" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.8/dist/js/bootstrap.bundle.min.js"></script>
</head>
<style>
    #nav {
        background-color: #2c3e50;
        z-index: 1020;
        position: sticky;
        top: 0;
    }

    .navbar {
        background-color: #2c3e50;
        padding: 0.75rem;
    }
    
    #logo {
        font-size: 24px;
        font-weight: bold;
        color: #ecf0f1;
        display: flex;
        align-items: center;
        gap: 10px;
        cursor: pointer;
    }

    #logo i {
        color: #1abc9c;
        font-size: 30px;
    }
</style>
<body>
    <nav class="navbar navbar-expand-lg" id="nav">
        <div class="container-fluid">
            <div id="logo">
                <i class="fas fa-blog"></i><span>My Blog</span>
            </div>
            <span class="navbar-text text-white">Dashboard</span>
        </div>
    </nav>
</body>
</html>