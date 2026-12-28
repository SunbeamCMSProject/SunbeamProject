const express = require("express")
require("dotenv").config()
const moduleRouter = require("./routes/module")
const scheduleRouter = require("./routes/schedule")

const app = express()
app.use(express.json())
app.use("/module",moduleRouter)
app.use("/schedule",scheduleRouter)

app.listen(process.env.PORT,(err)=>{
    console.log(`Server is running at ${process.env.PORT}`)
})
