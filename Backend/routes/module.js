const express = require("express")
const dotenv = require("dotenv")

const db = require("../utils/db")
const { success, error } = require("../utils/apiResponse")
const { authenticate, authorize } = require("../middleware/auth")
const router = express.Router()

router.get("/course/:courseId", authenticate, authorize('admin', 'staff'), async (req,res)=>{
    const sql = "SELECT * FROM modules WHERE course_id = ?"
    const [result] = await db.execute(sql,[req.params.courseId])
    if (result[0])
    {
        res.json({success : result})
    }else{
         res.json({error : "Module doesn't exist!"})
    }
})

router.get("/:moduleId", authenticate, authorize('admin', 'staff'), async (req,res)=>{
    const sql = "SELECT * FROM modules WHERE module_id = ?"
    const [result] = await db.execute(sql,[req.params.moduleId])
    if (result[0])
    {
        res.json({success : result})
    }else{
         res.json({error : "Module doesn't exist!"})
    }
})

router.post("/add", authenticate, authorize('admin'), async (req,res)=>{
    const sql = "INSERT INTO modules(course_id, module_name, description, planned_hours, status) VALUES(?,?,?,?,?)"
    const {course_id, module_name, description, planned_hours, status} = req.body
    const [result] = await db.execute(sql,[course_id, module_name, description, planned_hours, status])
    if(result.affectedRows === 1)
        res.json({success:("Module created successfully")})
    else
         res.json({error:"Module Not Created"})
})

router.put("/:moduleId", authenticate, authorize('admin'), async (req,res)=>{
    const sql = "UPDATE modules SET module_name = ? , description = ?, planned_hours = ?, status = ? WHERE module_id = ?"
    const {module_name, description, planned_hours, status} = req.body
    const [result] = await db.execute(sql,[module_name, description, planned_hours, status, req.params.moduleId])
    if(result.affectedRows === 1)
        res.json({success:("Module updated successfully")})
    else
        res.json({error:("Failure in update saving")})
})

router.delete("/:moduleId", authenticate, authorize('admin'), async (req,res)=>{
    const sql = "DELETE FROM modules WHERE module_id = ?"
    const [result] = await db.execute(sql,[req.params.moduleId])
    if(result.affectedRows === 1)
        res.json({success : ("Module Deleted successfully")})
    else
        res.json({error : ("Failure in Deleting Module")})
})

module.exports = router


