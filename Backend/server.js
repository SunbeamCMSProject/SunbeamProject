const express = require("express")
require("dotenv").config()
const loginRouter = require('./routes/login')
const staffRouter = require("./routes/user")
const courseRouter = require("./routes/course")
const moduleRouter = require("./routes/module")
const scheduleRouter = require("./routes/schedule")
<<<<<<< Updated upstream
const logRouter = require("./routes/logs")
const staffDashboardRouter = require("./routes/staffDashboard")
=======

const logRouter = require("./routes/logs")
const staffDashboardRouter = require("./routes/staffDashboard")

>>>>>>> Stashed changes
const weeklyScheduleRouter = require("./routes/WeeklySchedule");
const dashboard = require("./routes/adminDashboard");

const app = express()
app.use(express.json())
app.use("/auth", loginRouter)
app.use("/staff", staffRouter)
app.use("/course", courseRouter)
app.use("/module",moduleRouter)
app.use("/schedule",scheduleRouter)
app.use("/logs", logRouter)
app.use("/dashboard",staffDashboardRouter)
app.use("/schedule", weeklyScheduleRouter);
app.use("/dashboard", dashboard);

<<<<<<< Updated upstream
=======

>>>>>>> Stashed changes
app.listen(process.env.PORT,(err)=>{
    
    console.log(`Server is running at ${process.env.PORT}`)
})
