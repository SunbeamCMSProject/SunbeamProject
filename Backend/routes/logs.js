
const express = require("express")
const { authenticate, authorize } = require("../middleware/auth")
const db = require("../utils/db")
const router = express.Router()

// get my teaching logs
router.get("/my", authenticate, authorize('staff'), async (req,res) => {
    const sql = "SELECT * FROM teaching_logs WHERE staff_id =?"

    const [result] = await db.execute(sql,[req.query.staff_id])

    if(result[0])
        res.json({success : result})
    else
        res.json({error : "No Teaching Logs found"})
})

// get all teaching logs
router.get("/all", authenticate, authorize('admin'), async (req,res) => {
    const sql = "SELECT * FROM teaching_logs"

    const [result] = await db.execute(sql)

    if(result[0])
        res.json({success : result})
    else
        res.json({error : "No Teaching Logs found"})
})

// get teaching log by id
router.get("/:logId", authenticate, authorize('admin', 'staff'), async (req,res) => {
    const sql = "SELECT * FROM teaching_logs WHERE log_id = ?"

    const [result] = await db.execute(sql,[req.params.logId])

    if(result[0])
        res.json({success : result})
    else
        res.json({error : "Teaching Log doesn't exist"})
})

// add teaching log
router.post("/add", authenticate, authorize('staff'), async (req,res) => {
    const sql = "INSERT INTO teaching_logs(schedule_id, staff_id, topics_covered, actual_start_time, actual_end_time, hours_completed, remark) VALUES(?,?,?,?,?,?,?)"

    const {schedule_id, staff_id, topics_covered, actual_start_time, actual_end_time, hours_completed, remark} = req.body

    const [result] = await db.execute(sql,[schedule_id, staff_id, topics_covered, actual_start_time, actual_end_time, hours_completed, remark])

    if(result.affectedRows === 1)
        res.json({success : "Teaching Log Submitted Successfully"})
    else
        res.json({error : "Teaching Log Not Submitted"})
})

// update teaching log
router.put("/:logId", authenticate, authorize('staff'), async (req,res) => {
    const sql = "UPDATE teaching_logs SET topics_covered = ?, actual_start_time = ?, actual_end_time = ?, hours_completed = ?, remark = ?, status = 'Pending' WHERE log_id = ? AND staff_id = ? AND status IN ('Pending','Rejected')"

    const {topics_covered, actual_start_time, actual_end_time, hours_completed, remark, staff_id} = req.body

    const [result] = await db.execute(sql,[topics_covered, actual_start_time, actual_end_time, hours_completed, remark, req.params.logId, staff_id])

    if(result.affectedRows === 1)
        res.json({success : "Teaching Log Updated Successfully"})
    else
        res.json({error : "Failure in Updating Teaching Log"})
})

// delete teaching log
router.delete("/:logId", authenticate, authorize('staff'), async (req,res) => {
    const sql = "DELETE FROM teaching_logs WHERE log_id = ? AND staff_id = ? AND status IN ('Pending','Rejected')"

    const [result] = await db.execute(sql,[req.params.logId,req.body.staff_id])

    if(result.affectedRows === 1)
        res.json({success : "Teaching Log Deleted Successfully"})
    else
        res.json({error : "Failure in Deleting Teaching Log"})
})

// review teaching log
router.put("/:logId/review", authenticate, authorize('admin'), async (req, res) => {
    try {
        const { status, rejectionReason } = req.body;

        let sql = "";
        let values = [];

        if (status === "approved") {
            sql = `
                UPDATE teaching_logs
                SET status = 'Approved',
                    reviewed_at = NOW()
                WHERE log_id = ? AND status = 'Pending'
            `;

            values = [req.params.logId];
        }
        else if (status === "rejected") {

            if (!rejectionReason) {
                return res.json({
                    error: "Rejection Reason is Required"
                });
            }

            sql = `
                UPDATE teaching_logs
                SET status = 'Rejected',
                    rejection_reason = ?,
                    reviewed_at = NOW()
                WHERE log_id = ? AND status = 'Pending'
            `;

            values = [rejectionReason, req.params.logId];
        }
        else {
            return res.json({
                error: "Invalid Teaching Log Status"
            });
        }

        const [result] = await db.execute(sql, values);

        if (result.affectedRows === 1) {
            res.json({
                success: `Teaching Log ${status} Successfully`
            });
        }
        else {
            res.json({
                error: "Failure in Reviewing Teaching Log. Check whether the log exists and is Pending."
            });
        }

    }
    catch (err) {
        console.log("Review Error:", err);
        res.status(500).json({
            error: err.message
        });
    }
});

module.exports = router
