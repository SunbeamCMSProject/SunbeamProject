const express = require("express")
const dotenv = require("dotenv")

const db = require("../utils/db")
const { success, error } = require("../utils/apiResponse")
const router = express.Router()

router.get("/all",async (req,res)=>{
    const [result] = await db.execute("SELECT * FROM schedules")
    if (result[0])
    {
        res.json({success : result})
    }else{
         res.json({error : "Module doesn't exist!"})
    }
})

router.get("/my",async (req,res)=>{
    const sql = "SELECT * FROM schedules WHERE module_id = ?"
    const [result] = await db.execute(sql,[req.params.moduleId])
    if (result[0])
    {
        res.json({success : result})
    }else{
         res.json({error : "Module doesn't exist!"})
    }
})

router.post("/add",async (req,res)=>{
    const sql = "INSERT INTO schedules(course_id, module_name, description, planned_hours, status) VALUES(?,?,?,?,?)"
    const {course_id, module_name, description, planned_hours, status} = req.body
    const [result] = await db.execute(sql,[course_id, module_name, description, planned_hours, status])
    if(result.affectedRows === 1)
        res.json({success:("Module created successfully")})
    else
         res.json({error:"Module Not Created"})
})

router.get("/:scheduleId",async (req,res)=>{
    const sql = "UPDATE schedules SET module_name = ? , description = ?, planned_hours = ?, status = ? WHERE module_id = ?"
    const {module_name, description, planned_hours, status} = req.body
    const [result] = await db.execute(sql,[module_name, description, planned_hours, status, req.params.moduleId])
    if(result.affectedRows === 1)
        res.json({success:("Module updated successfully")})
    else
        res.json({error:("Failure in update saving")})
})

router.put("/:scheduleId",async (req,res)=>{
    const sql = "UPDATE schedules SET module_name = ? , description = ?, planned_hours = ?, status = ? WHERE module_id = ?"
    const {module_name, description, planned_hours, status} = req.body
    const [result] = await db.execute(sql,[module_name, description, planned_hours, status, req.params.moduleId])
    if(result.affectedRows === 1)
        res.json({success:("Module updated successfully")})
    else
        res.json({error:("Failure in update saving")})
})

router.delete("/:scheduleId",async (req,res)=>{
    const sql = "DELETE FROM schedules WHERE module_id = ?"
    const [result] = await db.execute(sql,[req.params.moduleId])
    if(result.affectedRows === 1)
        res.json({success : ("Module Deleted successfully")})
    else
        res.json({error : ("Failure in Deleting Module")})
})

module.exports = router


