const express = require('express')
const db = require('../utils/db')
const {success, error} = require('../utils/apiResponse')
const { authenticate, authorize } = require('../middleware/auth')
const router = express.Router()

router.post('/add', authenticate, authorize('admin'), async (req, res) => {
    const query = "INSERT INTO courses(course_name, description, start_date, end_date, total_planned_hours, status) VALUES(?, ?, ?, ?, ?, ?)"
    const {course_name, description, start_date, end_date, total_planned_hours, status} = req.body
    const [result] = await db.execute(query, [course_name, description, start_date, end_date, total_planned_hours, status])

    if(result.affectedRows === 1){
        res.json(success({course_id: result.insertId, course_name, description, start_date, end_date, total_planned_hours, status}))
    }else{
        res.json(error("Course not saved..."))
    }
})

router.get('/all', authenticate, authorize('admin', 'staff'),async (req, res) => {
    const query = "SELECT * FROM courses";
    const[result] = await db.execute(query)
    res.json(result)
})

// router.get('/:courseId', authenticate, authorize('admin', 'staff'), async (req, res) => {
//     const query = "SELECT * FROM courses WHERE course_id=?";
//     const[result] = await db.execute(query, [req.params.courseId])
//     res.json(result)
// })

router.put('/:courseId', authenticate, authorize('admin'), async (req, res) => {
    const query = "UPDATE courses SET course_name=?, description=?, start_date=?, end_date=?, total_planned_hours=?, status=? WHERE course_id=?"
    const {course_name, description, start_date, end_date, total_planned_hours, status} = req.body
    const [result] = await db.execute(query, [course_name, description, start_date, end_date, total_planned_hours, status, req.params.courseId])

    if(result.affectedRows === 1){
        res.json(success(result))
    }else{
        res.json(error("Course not updated..."))
    }
})

router.delete('/:courseId', authenticate, authorize('admin'), async (req, res) => {
    const query = "DELETE FROM courses WHERE course_id=?";
    const[result] = await db.execute(query, [req.params.courseId])
    res.json(result)
})

module.exports = router