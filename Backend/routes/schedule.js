const express = require("express")
const dotenv = require("dotenv")

const db = require("../utils/db")
const { success, error } = require("../utils/apiResponse")
const router = express.Router()

router.get("/all",async (req,res)=>{
    const sql = "SELECT s.course_id,s.module_id,m.modules_name,u.name, u.email, u.phone, u.designation, u.role, u.status FROM schedule as s join modules as m on s.module_id = m.module_id join users as u on u.user_id = s.user_id"
    const [result] = await db.execute(sql)
    if (result[0])
    {
        res.json({success : result})
    }else{
         res.json({error : "Schedule doesn't exist!"})
    }
})

router.get("/my",async (req,res)=>{
    const sql = "SELECT course_name,module_name,assi FROM schedules WHERE schedule_id = ?"
    const [result] = await db.execute(sql,[req.params.eId])
    if (result[0])
    {
        res.json({success : result})
    }else{
         res.json({error : "Schedule doesn't exist!"})
    }
})

router.get("/:scheduleId",async (req,res)=>{
    const sql = "SELECT * FROM schedules WHERE schedule_id = ?"
    const {module_name, description, planned_hours, status} = req.body
    const [result] = await db.execute(sql,[module_name, description, planned_hours, status, req.params.moduleId])
    if(result.affectedRows === 1)
        res.json({success:("Schedule updated successfully")})
    else
        res.json({error:("Failure in Schedule saving")})
})

router.post("/add",async (req,res)=>{
    const sql = "INSERT INTO schedules(course_id, module_id, staff_id, schedule_date, start_time, end_time,session_type, topic, status, created_by) VALUES(?,?,?,?,?,?,?,?,?,?)"
    const {course_id, module_id, staff_id, schedule_date, start_time, end_time,session_type, topic, status, created_by} = req.body
    const [result] = await db.execute(sql,[course_id, module_id, staff_id, schedule_date, start_time, end_time,session_type, topic, status, created_by])
    if(result[0])
        res.json({success:"Daily schedule created successfully"})
    else
         res.json({error:"Schedule Not Created"})
})

router.put("/:scheduleId",async (req,res)=>{
    const sql = "UPDATE schedules SET courseId : ? ,moduleId : ?, staffIds : ?, scheduleDate : ?,startTime :?, endTime:?,sessionType:?,topic:?,status:? WHERE schedule_id = ?"
    const {module_name, description, planned_hours, status} = req.body
    const [result] = await db.execute(sql,[module_name, description, planned_hours, status, req.params.moduleId])
    if(result.affectedRows === 1)
        res.json({success:("Schedule updated successfully")})
    else
        res.json({error:("Failure in Schedule saving")})
})

router.delete("/:scheduleId",async (req,res)=>{
    const sql = "DELETE FROM schedules WHERE schedule_id = ?"
    const [result] = await db.execute(sql,[req.params.moduleId])
    if(result.affectedRows === 1)
        res.json({success : ("Schedule Deleted successfully")})
    else
        res.json({error : ("Failure in Deleting Schedule")})
})

module.exports = router


