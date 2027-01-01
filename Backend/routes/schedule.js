const express = require("express")
const dotenv = require("dotenv")
const db = require("../utils/db")
const { authenticate, authorize } = require("../middleware/auth")
const { success, error } = require("../utils/apiResponse")
const router = express.Router()

router.get("/all", authenticate, authorize('admin'), async (req,res)=>{
    const sql = `SELECT
                s.schedule_id,
                s.schedule_date,
                s.start_time,
                s.end_time,
                s.session_type,
                s.topic,
                s.status,
                c.course_name,
                m.module_name,
                GROUP_CONCAT(u.name ORDER BY u.name SEPARATOR ', ') AS assigned_staff
                FROM schedules s
                JOIN courses c ON s.course_id = c.course_id
                JOIN modules m ON s.module_id = m.module_id
                LEFT JOIN schedule_assignments sa ON s.schedule_id = sa.schedule_id
                LEFT JOIN users u ON sa.staff_id = u.user_id
                GROUP BY s.schedule_id
                ORDER BY s.schedule_date DESC, s.start_time ASC
                ;`

    const [result] = await db.execute(sql)
    if (result[0])
        res.json({success : result})
})

router.get("/my", authenticate, authorize('staff'), async (req, res) => {
    const staff_id = req.user.id;
    const sql = `SELECT
                sa.staff_id,
                s.schedule_id,
                s.schedule_date,
                s.start_time,
                s.end_time,
                s.session_type,
                s.topic,
                s.status,
                c.course_name,
                m.module_name
            FROM schedule_assignments AS sa
            JOIN schedules s ON sa.schedule_id = s.schedule_id
            JOIN courses c ON s.course_id = c.course_id
            JOIN modules m ON s.module_id = m.module_id
            WHERE sa.staff_id = ?
            ORDER BY s.schedule_date DESC, s.start_time ASC`;

    const [result] = await db.execute(sql, [staff_id]);

    if (result.length > 0) {
        res.json({ success: result });
    } else {
        res.json({ error: "No schedules assigned to this staff member!" });
    }
});

router.get("/:scheduleId", authenticate, authorize('admin', 'staff'), async (req,res)=>{
    const sql = "SELECT * FROM schedules WHERE schedule_id = ?"
    const [result] = await db.execute(sql,[req.params.scheduleId])
    if (result[0])
    {
        res.json({success : result})
    }else{
         res.json({error : "Schedule Deatails doesn't exist!"})
    }
})

router.post("/add", authenticate, authorize('admin'), async (req,res)=>{
    const sql = "INSERT INTO schedules(course_id, module_id, staff_id, schedule_date, start_time, end_time,session_type, topic, status, created_by) VALUES(?,?,?,?,?,?,?,?,?,?)"
    const {course_id, module_id, staff_id, schedule_date, start_time, end_time,session_type, topic, status, created_by} = req.body
    const [result] = await db.execute(sql,[course_id, module_id, staff_id, schedule_date, start_time, end_time,session_type, topic, status, created_by])
    if(result.affectedRows === 1)
        res.json({success:("Daily Schedule created successfully")})
    else
        res.json({error:("Failure in Schedule saving")})
})

router.put("/:scheduleId", authenticate, authorize('admin'), async (req,res)=>{
    const sql = "UPDATE schedules SET course_id = ?, module_id = ?, staff_id = ?, schedule_date = ?, start_time = ?, end_time = ?,session_type = ?, topic = ?, status = ? WHERE schedule_id = ?"
    const {course_id, module_id, staff_id, schedule_date, start_time, end_time,session_type, topic, status} = req.body
    const [result] = await db.execute(sql,[course_id, module_id, staff_id, schedule_date, start_time, end_time,session_type, topic, status,req.params.scheduleId])
    if(result.affectedRows === 1)
        res.json({success:("Daily Schedule updated successfully")})
    else
        res.json({error:("Failure in Schedule updating")})
})

router.delete("/:scheduleId", authenticate, authorize('admin'), async (req,res)=>{
    const sql = "DELETE FROM schedules WHERE schedule_id = ?"
    const [result] = await db.execute(sql,[req.params.scheduleId])
    if(result.affectedRows === 1)
        res.json({success : ("Daily schedule deleted successfully")})
    else
        res.json({error : ("Failure in Deleting Schedule")})
})

module.exports = router


