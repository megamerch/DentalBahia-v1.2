# Supabase File Upload Size Configuration

## Issue
You're getting "File size exceeds upload limit" error even though you have a Pro plan.

## Root Cause
The project-level file upload size limit needs to be manually configured in the Supabase Dashboard. This setting defaults to 50MB regardless of your plan.

## Solution: Configure Upload Limit in Supabase Dashboard

### Step-by-Step Instructions:

1. **Open Supabase Dashboard**
   - Go to https://supabase.com/dashboard
   - Select your project

2. **Navigate to Storage Settings**
   - Click on **"Settings"** in the left sidebar (gear icon at bottom)
   - Click on **"Storage"** in the settings menu

3. **Update File Upload Size Limit**
   - Look for the setting: **"File upload size limit"**
   - Change the value from default (50) to **5000** (for 5GB)
   - You can set any value up to 5000 MB (5GB) with Pro plan

4. **Save Changes**
   - Click **"Save"** or **"Update"** button
   - Wait for confirmation message

5. **Test Upload**
   - Return to your application
   - Try uploading your DICOM file again
   - It should now work for files up to 5GB

## Configuration Details

### Your Current Setup:
- **Plan**: Pro
- **Maximum Allowed**: 5GB per file
- **Bucket**: `dicom-files` (configured correctly)
- **File Size Limit in Bucket**: NULL (unlimited within project constraints)

### What Needs to Change:
- **Project-level setting**: Must be set in Dashboard UI
- **Recommended value**: 5000 MB (5GB)
- **Current default**: 50 MB (needs to be increased)

## Alternative: Using Supabase CLI (Optional)

If you prefer using CLI:

```bash
# Install Supabase CLI if not already installed
npm install -g supabase

# Login to your project
supabase login

# Link to your project
supabase link --project-ref YOUR_PROJECT_REF

# Update storage config (Note: This may not work for all settings)
# It's recommended to use the Dashboard instead
```

## Verification

After making changes, verify by:

1. **Check in Dashboard**
   - Settings > Storage > File upload size limit should show 5000 MB

2. **Test with Upload**
   - Try uploading a large DICOM file (>50MB)
   - Should succeed without errors

3. **Check Usage**
   - Settings > Usage > Storage section
   - Monitor your storage usage

## Important Notes

- **This is a one-time configuration**
- Setting applies to all buckets in the project
- Does not affect storage quota, only max file size per upload
- With Pro plan, you have 8GB total storage
- Large files (>6MB) automatically use resumable uploads

## Troubleshooting

### Still getting errors after configuration?

1. **Clear browser cache** and try again
2. **Wait 1-2 minutes** for settings to propagate
3. **Check file size**: Ensure it's actually under 5GB
4. **Check storage quota**: Go to Settings > Usage
5. **Check network**: Large uploads need stable connection

### Error Messages Guide

- **"exceeded the maximum allowed size"** → Increase project upload limit in Dashboard
- **"Storage quota exceeded"** → Delete old files or upgrade storage capacity
- **"Payload too large"** → Same as above, increase in Dashboard settings

## Support

If issues persist:
1. Contact Supabase support via Dashboard
2. Provide your project ref
3. Mention you've already configured upload limit
4. Share the specific error message

## Quick Checklist

- [ ] Pro plan active and verified
- [ ] Logged into Supabase Dashboard
- [ ] Navigated to Settings > Storage
- [ ] Set "File upload size limit" to 5000 MB
- [ ] Saved changes
- [ ] Waited 1-2 minutes
- [ ] Tested with file upload
- [ ] Verified upload succeeds

---

**Remember**: This is a project-level setting that must be changed through the Supabase Dashboard UI. It cannot be changed via SQL queries or through the application code.
