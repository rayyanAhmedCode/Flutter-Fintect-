const db = require('../config/db');

exports.getNotifications = async (req, res) => {
  try {
    const result = await db.query(
      'SELECT * FROM notifications WHERE user_id = $1 ORDER BY created_at DESC LIMIT 50',
      [req.user.id]
    );

    return res.status(200).json({
      success: true,
      notifications: result.rows
    });
  } catch (err) {
    console.error('Fetch notifications error:', err);
    return res.status(500).json({ success: false, message: 'Failed to retrieve notifications.' });
  }
};

exports.deleteNotification = async (req, res) => {
  const { id } = req.params;

  try {
    const checkRes = await db.query(
      'SELECT * FROM notifications WHERE id = $1 AND user_id = $2',
      [id, req.user.id]
    );

    if (checkRes.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'Notification not found.' });
    }

    await db.query('DELETE FROM notifications WHERE id = $1', [id]);

    return res.status(200).json({
      success: true,
      message: 'Notification dismissed successfully.'
    });
  } catch (err) {
    console.error('Dismiss notification error:', err);
    return res.status(500).json({ success: false, message: 'Failed to dismiss notification.' });
  }
};
