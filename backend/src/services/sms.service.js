const sendSms = async (phoneNumber, otp) => {
  // Simulating SMS sending by printing to backend console
  console.log('\n=========================================');
  console.log(`📱 SMS TO: ${phoneNumber}`);
  console.log(`🔑 YOUR OTP IS: ${otp}`);
  console.log('=========================================\n');
  return true;
};

module.exports = { sendSms };