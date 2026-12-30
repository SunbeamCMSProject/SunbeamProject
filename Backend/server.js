const express = require("express")
require("dotenv").config()
const moduleRouter = require("./routes/module")
const scheduleRouter = require("./routes/schedule")
<<<<<<< HEAD
const logRouter = require("./routes/logs")
const staffDashboardRouter = require("./routes/staffDashboard")
=======
const weeklyScheduleRouter = require("./routes/WeeklySchedule");
const dashboard = require("./routes/adminDashboard");
>>>>>>> e133ffec2432f5bb3b82f38fd38d7790a6313864

const app = express()
app.use(express.json())
app.use("/module",moduleRouter)
app.use("/schedule",scheduleRouter)
<<<<<<< HEAD
app.use("/logs", logRouter)
app.use("/dashboard",staffDashboardRouter)
=======
app.use("/schedule", weeklyScheduleRouter);
app.use("/dashboard", dashboard);


>>>>>>> e133ffec2432f5bb3b82f38fd38d7790a6313864

app.listen(process.env.PORT,(err)=>{
    
    console.log(`Server is running at ${process.env.PORT}`)
})
