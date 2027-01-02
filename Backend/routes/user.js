const express = require('express')
const db = require('../utils/db')
const {success, error} = require('../utils/apiResponse')
const {authenticate, authorize} = require('../middleware/auth')
const bcrypt = require('bcrypt')
const router = express.Router()


router.post('/add', authenticate, authorize('admin'), async(req, res) => {
    const {name, email, password, phone, designation, role} = req.body
    const hashedPassword = await bcrypt.hash(password, 10)
    const query ="INSERT INTO users(name, email, password, phone, designation, role) VALUES (?, ?, ?, ?, ?, ?)"
    const [result] = await db.execute(query, [name, email, hashedPassword, phone, designation, role])
    if(result.affectedRows === 1){
        res.json(success({name, designation, role}))
    }else{
        res.json(error("Staff not saved..."))
    }
})

router.get('/all', authenticate, authorize('admin'), async (req, res) => {
    const sql = "SELECT * FROM users"
    const [rows] = await db.execute(sql)
    const users = rows.map(({ password, ...rest }) => ({
        ...rest,
        password: "*********"
    }))
    res.json(success(users))
    rows.map(row => ({...row, password: "*********"}))
    //delete user["passwd"]
    res.json(rows)
})

router.get('/:staffId', authenticate, authorize('admin'), async (req, res) => {
    const query = "SELECT * FROM users WHERE user_id=?";
    const[result] = await db.execute(query, [req.params.staffId])
    res.json(result)
})

router.put('/update/:staffId', authenticate, authorize('admin'), async(req, res) => {
    const query = "UPDATE users SET name=?, email=?, phone=?,designation=? WHERE user_id=?"
    const {name, email, phone, designation} = req.body
    const [result] = await db.execute(query, [name, email, phone, designation, req.params.staffId])
    res.json(success(result))
})

router.delete('/deactivate/:staffId',authenticate, authorize('admin'), async (req, res) => {
    const query = "DELETE FROM users WHERE user_id = ?"
    const [result] = await db.execute(query, [req.params.staffId])
    res.json(success({result}))
})

router.put('/activate/:staffId', authenticate, authorize('admin'), async(req, res) => {
    const query = "UPDATE users SET status=? WHERE user_id=?"
    const {status} = req.body
    const [result] = await db.execute(query, [status, req.params.staffId])
    res.json(success(result))
})

module.exports = router