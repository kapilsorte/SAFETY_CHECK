const nodemailer = require('nodemailer');
const env = require('../config/env');

const transporter = nodemailer.createTransport({
  host: env.smtp.host,
  port: env.smtp.port,
  secure: env.smtp.port == 465,
  auth: {
    user: env.smtp.user,
    pass: env.smtp.pass,
  },
});

const sendEmail = async (email, otp) => {
  const mailOptions = {
    from: `"Safe App" <${env.smtp.from}>`,
    to: email,
    subject: 'Your Authentication Code',
    text: `Your verification code is: ${otp}. It will expire in 5 minutes.`,
    html: `<b>Your verification code is: <span style="font-size: 24px;">${otp}</span></b><br>It will expire in 5 minutes.`,
  };

  await transporter.sendMail(mailOptions);
};

module.exports = { sendEmail };