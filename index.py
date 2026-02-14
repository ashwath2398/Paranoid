import boto3
import json
import os

def lambda_handler(event, context):
    print("Budget exceeded! Emergency shutdown initiated.")

    #get list of all regions to ensure we stop all instances
    ec2 = boto3.client('ec2')
    regions = [region['RegionName'] for region in ec2.describe_regions()['Regions']]
    for region in regions:
        print(f"Checking region: {region}")
        ec2 = boto3.resource('ec2', region_name=region)
        instances = ec2.instances.filter(Filters=[{'Name': 'instance-state-name', 'Values': ['running']}])

        #check if instances have safe mode tag if yes then skip stopping them
        for instance in instances:
            tags = {tag['Key']: tag['Value'] for tag in instance.tags or []}
            if tags.get('SafeMode') == 'True':
                print(f"Skipping instance {instance.id} in region {region} due to SafeMode tag.")
                continue

            #kill the instance
            print(f"Stopping instance {instance.id} in region {region}.")
            instance.stop()
    return {
        'statusCode': 200,
        'body': json.dumps('Emergency shutdown completed.')
    }
        