const express = require("express")
require("dotenv").config()
const moduleRouter = require("./routes/module")
const scheduleRouter = require("./routes/schedule")
const logRouter = require("./routes/logs")
const staffDashboardRouter = require("./routes/staffDashboard")

const app = express()
app.use(express.json())
app.use("/module",moduleRouter)
app.use("/schedule",scheduleRouter)
app.use("/logs", logRouter)
app.use("/dashboard",staffDashboardRouter)

app.listen(process.env.PORT,(err)=>{
    console.log(`Server is running at ${process.env.PORT}`)
})
